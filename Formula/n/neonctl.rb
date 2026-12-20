class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.22.1.tgz"
  sha256 "0b5e8cfeca3fac767eae701674f2d29a5a5f3a8d79fe071f9348054795b7512b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9df323b5750f5db88da3403e5944d7a30d65baea441faa6c514649b7b7b4bf87"
    sha256 cellar: :any,                 arm64_golden_gate: "85742a7e110f0729fa338d3fa3e4f89092a95ce14976bd04f6af1d7fc4182f86"
    sha256 cellar: :any,                 arm64_tahoe:       "85742a7e110f0729fa338d3fa3e4f89092a95ce14976bd04f6af1d7fc4182f86"
    sha256 cellar: :any,                 arm64_sequoia:     "85742a7e110f0729fa338d3fa3e4f89092a95ce14976bd04f6af1d7fc4182f86"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a95674454c28b8540534a88f79c0ab2ccb22c795dcc48cd1831c57728465c00c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "602a953114075f59fbdd938a2783f8371d4c9cc73e87e9e781ac4fcbd08c9ced"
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
