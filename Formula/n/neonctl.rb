class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.19.2.tgz"
  sha256 "d91c6456f9bb89183b7f0e141650295677c700114b7eead60916ba24d3130548"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8f9379e8399f9d0314b2c538056255ce8ac8ca9bd358384207c2322432aecc91"
    sha256 cellar: :any,                 arm64_golden_gate: "909bb254aab64776dfe9d291d9838982547c2b6268e36b3785520fddcad84ede"
    sha256 cellar: :any,                 arm64_tahoe:       "909bb254aab64776dfe9d291d9838982547c2b6268e36b3785520fddcad84ede"
    sha256 cellar: :any,                 arm64_sequoia:     "909bb254aab64776dfe9d291d9838982547c2b6268e36b3785520fddcad84ede"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "545d9f309c053cbe680adacc8afd9c1199988392c859a367446280ac6e56fd75"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "817c082838a01eb55ba7b93f78040aad26e1599deb2e6678a9bd3eb5cb9f3ec2"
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
