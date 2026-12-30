class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.26.0.tgz"
  sha256 "60b3aad8c7d285e14785ebbbc8893a54e5e32423d99d7d72b20d3ef3167b7d42"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "09004223ce6818becfb6dca9dbf8171b2bc8df6401040329e97b5cb86d10e6e0"
    sha256 cellar: :any,                 arm64_golden_gate: "55f9f65cc1a9a593bf8d6cd2eba5bf401397d6b51065cb094328f0d45be264b5"
    sha256 cellar: :any,                 arm64_tahoe:       "55f9f65cc1a9a593bf8d6cd2eba5bf401397d6b51065cb094328f0d45be264b5"
    sha256 cellar: :any,                 arm64_sequoia:     "55f9f65cc1a9a593bf8d6cd2eba5bf401397d6b51065cb094328f0d45be264b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "90869d3a059c320f180dc66c2901040d8497843eac73b8802a0e0b9973a47426"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dca043d7bd3bf73d1ee0da5774c6c4ee95095c54d202767b07bba0d73c9572db"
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
