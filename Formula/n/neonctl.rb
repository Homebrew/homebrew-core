class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.23.0.tgz"
  sha256 "d78ffc3047c74381945700ada7191a738a2cad3120dc6acc3008f5b97977eb4b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "99ca17bfa9bfc61fe4761ba1df687ad713dd1c382844d41e9e5b58bbdf81fee0"
    sha256 cellar: :any,                 arm64_golden_gate: "a4a13e6581436f924f1a0430a95c776758cbed92c09832142a6feb1d4ae44c16"
    sha256 cellar: :any,                 arm64_tahoe:       "a4a13e6581436f924f1a0430a95c776758cbed92c09832142a6feb1d4ae44c16"
    sha256 cellar: :any,                 arm64_sequoia:     "a4a13e6581436f924f1a0430a95c776758cbed92c09832142a6feb1d4ae44c16"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db6b5f508e9bd5ceb9a48a19c127f58fe6ddfcec73406d175fafeb6306b94860"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "af5ce558eece20f7f52b44361478a3f4fbfca71ff9d85be181967ba6abc51627"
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
