class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.22.5.tgz"
  sha256 "1dcab1655879ee0a630db4af33a80b66874c4603be4f8a33e58388cd3d886713"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "eb833d4ee7e45ca0767767ef40ad7b6e688efe48c29394a6402482c3ae12911b"
    sha256 cellar: :any,                 arm64_golden_gate: "2b24bbe60aae6be2aaf1cbd2e1d491aa3851453d3bf67d13db2227d558499a51"
    sha256 cellar: :any,                 arm64_tahoe:       "2b24bbe60aae6be2aaf1cbd2e1d491aa3851453d3bf67d13db2227d558499a51"
    sha256 cellar: :any,                 arm64_sequoia:     "2b24bbe60aae6be2aaf1cbd2e1d491aa3851453d3bf67d13db2227d558499a51"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b498ef2400e36fa5ea6d615ed0fe5b305d3f80a1b2694d291886056c4cf0d91b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5d7e640f3fb71545dcb3c0206a7f720e2a36fff942c030621c1efab824fd59bb"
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
