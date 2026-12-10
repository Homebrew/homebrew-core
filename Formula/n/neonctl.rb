class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.15.3.tgz"
  sha256 "357391ddd79ae6d65bdcb301ebefc27d69057991effa17ead50eaaf8f24881f6"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "18dafe67f93861bfc4dab69a530f5d004ce1913d2fe7eea84bba13d7c13cd549"
    sha256 cellar: :any,                 arm64_golden_gate: "85f9ab27d22c177b8cd0ddfb97b7cf34f9d136742c28eba730f4eea0b6bafe12"
    sha256 cellar: :any,                 arm64_tahoe:       "85f9ab27d22c177b8cd0ddfb97b7cf34f9d136742c28eba730f4eea0b6bafe12"
    sha256 cellar: :any,                 arm64_sequoia:     "85f9ab27d22c177b8cd0ddfb97b7cf34f9d136742c28eba730f4eea0b6bafe12"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7b3044a0b3453495c89c37b3f6b330f581bbfddfac969c725e9b0748e01d58ec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "98313f8d26734d095be63d09aff16681d82011ec8da9678089204238df1e8621"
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
