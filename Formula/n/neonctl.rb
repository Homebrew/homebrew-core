class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.19.3.tgz"
  sha256 "802c60dbaa0635d2f3fec6b595a8c1df636a4354443e7d584e5cdffb8d3cbac6"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "635749eb45a1fa7dc7fc3059d9455154757dfd5242d7d6942ebc08951f31ce4d"
    sha256 cellar: :any,                 arm64_golden_gate: "b5970933b26b461dd2f1f73a91730c80623a954bc45a2ea9cb40c012a91ff2fa"
    sha256 cellar: :any,                 arm64_tahoe:       "b5970933b26b461dd2f1f73a91730c80623a954bc45a2ea9cb40c012a91ff2fa"
    sha256 cellar: :any,                 arm64_sequoia:     "b5970933b26b461dd2f1f73a91730c80623a954bc45a2ea9cb40c012a91ff2fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f25dc26f82c8cf270c0d69d299dd3bfadf011aebe9f3c69954a0598f1ae3546"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a954eaa2bb9c7adf5c132478d546832b61d4ff6cf94640ca8f4c5f1bdc6cb921"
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
