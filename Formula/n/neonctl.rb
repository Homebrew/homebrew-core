class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.16.1.tgz"
  sha256 "bb23fc8b123273e8e0eb9cac2cd8e93116e9d21cf41936c783b14faa81eca58c"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1d8aa3d8f8f32d922f1a357839239dda99f59cb324fc4e2281c122851ff4b54d"
    sha256 cellar: :any,                 arm64_golden_gate: "728060375ef0608fe58a01509ba21326f18e749c09e0e7a792570cf8fff05d83"
    sha256 cellar: :any,                 arm64_tahoe:       "728060375ef0608fe58a01509ba21326f18e749c09e0e7a792570cf8fff05d83"
    sha256 cellar: :any,                 arm64_sequoia:     "728060375ef0608fe58a01509ba21326f18e749c09e0e7a792570cf8fff05d83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "820eb16bb8c0946fe652b25123ce098e5c0cf2270ce76759facee65b33a2bea8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "49474ebffb4ba198ca94ccc869475d2c25d0ec9df02e585f8cc1dfe896e64af6"
  end

  depends_on "esbuild" # replaces the bundled copy
  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    %w[neonctl neon].each do |cmd|
      generate_completions_from_executable(bin/cmd, "completion", shells: [:bash, :zsh])
    end

    node_modules = libexec/"lib/node_modules/neonctl/node_modules"

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-fs,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    # Remove bundled esbuild to use the `esbuild` formula from PATH; delete the
    # whole module so neonctl falls back to PATH. Symlinks first to avoid dangling.
    node_modules.glob("**/.bin/esbuild").each { |bin| rm(bin) }
    node_modules.glob("**/{esbuild,@esbuild}").select(&:directory?).each { |dir| rm_r(dir) }
  end

  test do
    output = shell_output("#{bin}/neonctl --api-key DOES-NOT-EXIST projects create 2>&1", 1)
    assert_match("Authentication failed", output)

    # `neonctl dev` bundles the function with esbuild and serves it, exercising
    # the `esbuild` dependency. Keep the source in its own dir: `dev` watches the
    # source's directory and restarts on any change, so the log must live outside it.
    (testpath/"neon").mkpath
    (testpath/"neon/index.ts").write <<~TS
      export default async () => new Response("Hello, Homebrew!");
    TS
    port = free_port
    log = testpath/"dev.log"
    # Poll instead of using FSEvents, which the `brew test` sandbox denies
    ENV["CHOKIDAR_USEPOLLING"] = "1"
    with_test_process(bin/"neonctl", "dev", "--source", testpath/"neon/index.ts", "--port", port.to_s,
                      "--config-dir", testpath/"config", "--analytics", "false",
                      out: log.to_s, err: log.to_s) do
      Timeout.timeout(60) do
        loop do
          contents = log.read if log.exist?
          break if contents&.include?("localhost:#{port}")

          refute_match "bundle failed", contents.to_s
          sleep 0.5
        end
      end
      assert_match "Hello, Homebrew!",
                   shell_output("curl --silent --retry 5 --retry-connrefused --retry-all-errors " \
                                "127.0.0.1:#{port}/")
    end
  end
end
