class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.26.0.tgz"
  sha256 "60b3aad8c7d285e14785ebbbc8893a54e5e32423d99d7d72b20d3ef3167b7d42"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5f3f44474c8954332d35bf95ff7bb0f83e67dc14dd49145c9b32a5f66c24590d"
    sha256 cellar: :any,                 arm64_golden_gate: "aa53634e9d625255c1bb0881cdce6b8cb45f1913b723d2be24d8b5745ec85509"
    sha256 cellar: :any,                 arm64_tahoe:       "aa53634e9d625255c1bb0881cdce6b8cb45f1913b723d2be24d8b5745ec85509"
    sha256 cellar: :any,                 arm64_sequoia:     "aa53634e9d625255c1bb0881cdce6b8cb45f1913b723d2be24d8b5745ec85509"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3458f7c997ccecf518534a03cac5ca020dfafa5d244de28e597e7bbc3c75d55"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3cec61828c478708e6753fac6ea0d61efa6948fe46a40463effe210251f332bd"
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
