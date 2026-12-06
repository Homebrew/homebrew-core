class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.15.0.tgz"
  sha256 "1d30707466cfa8c3b7a0de7d0dd17203a3c485cf0b43ab851dea1eefd8bfcc95"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "20773be20eb1b67468e05c603266f875438e2d00773f15f890c09b30f996d0b3"
    sha256 cellar: :any,                 arm64_golden_gate: "dd30b07e21bce8ec61149eb67be1fa6c86fc986f1ed1a4b58bf91034f46d665a"
    sha256 cellar: :any,                 arm64_tahoe:       "dd30b07e21bce8ec61149eb67be1fa6c86fc986f1ed1a4b58bf91034f46d665a"
    sha256 cellar: :any,                 arm64_sequoia:     "dd30b07e21bce8ec61149eb67be1fa6c86fc986f1ed1a4b58bf91034f46d665a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e9c69b956251b6249c5d939f6cfa4cd38a87810170b92aae4e0f7f4344b2fd5d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6e0c3e3fdd12e46fcc124baefe631abc121e704f973b71be9298cf74403c7e13"
  end

  depends_on "esbuild" # replaces the bundled copy
  depends_on "node"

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
