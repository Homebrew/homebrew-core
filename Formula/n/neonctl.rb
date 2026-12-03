class Neonctl < Formula
  desc "Neon CLI tool"
  homepage "https://neon.com/docs/cli"
  url "https://registry.npmjs.org/neonctl/-/neonctl-9.11.3.tgz"
  sha256 "c57f8cb3669d162174bb6d583b8809b39c095e2ad4f1a60c548a1db0da3eb06f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4c4aeada2ae1b9fdc6dc4bdb703880080f672c382d9c16eeb326ebfb77b1e0d3"
    sha256 cellar: :any,                 arm64_golden_gate: "82dac93cda702063bd69135a74bcd2bf6ed3cccdfa94e286ea0b4ac96738bbb8"
    sha256 cellar: :any,                 arm64_tahoe:       "82dac93cda702063bd69135a74bcd2bf6ed3cccdfa94e286ea0b4ac96738bbb8"
    sha256 cellar: :any,                 arm64_sequoia:     "82dac93cda702063bd69135a74bcd2bf6ed3cccdfa94e286ea0b4ac96738bbb8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f32464abff97c5bca22c8b3881b8664a44c4b7d89336e31fd5037a65b9935dd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ab6badbd61916d10ec81198ddfad4a09a3cde5885f3d84af89ab891a17b8a52a"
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
    pid = spawn bin/"neonctl", "dev", "--source", testpath/"neon/index.ts", "--port", port.to_s,
                "--config-dir", testpath/"config", "--analytics", "false",
                out: log.to_s, err: log.to_s
    begin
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
    ensure
      begin
        Process.kill("TERM", pid)
        Process.wait(pid)
      rescue Errno::ESRCH, Errno::ECHILD
        nil
      end
    end
  end
end
