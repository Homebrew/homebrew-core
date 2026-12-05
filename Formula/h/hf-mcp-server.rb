class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.4.tgz"
  sha256 "c7a51b6af9a6e8b965d13d8336aec46629b87bc88d001a4151f62aa2b62d8672"
  license "MIT"

  bottle do
    manifest_sha256 "5f50a68267e55dd47568cacbad4e4a21d2993d1f2e4c1742ec5337431360c33b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ea42108be6bd72ca2846a70a73adc4c385eb0c4f387c06b4a9b24a0dd2f15d7c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea42108be6bd72ca2846a70a73adc4c385eb0c4f387c06b4a9b24a0dd2f15d7c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea42108be6bd72ca2846a70a73adc4c385eb0c4f387c06b4a9b24a0dd2f15d7c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb797f173336238c84988a0d853069dd47b93d4f9fb8229f9cab32e677680526"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "eb797f173336238c84988a0d853069dd47b93d4f9fb8229f9cab32e677680526"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@llmindset/hf-mcp-server/node_modules"
    # Remove incompatible and unneeded Bun binaries.
    rm_r(node_modules.glob("@oven/bun-*"))
    # Remove dev-mode-only bundler and CSS-toolchain prebuilts.
    prebuilts = %w[
      @rollup/rollup
      @rolldown/binding
      @tailwindcss/oxide
      lightningcss
      vite/node_modules/lightningcss
    ]
    rm_r(node_modules.glob("{#{prebuilts.join(",")}}-*"))

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    ENV["TRANSPORT"] = "stdio"
    ENV["DEFAULT_HF_TOKEN"] = "hf_testtoken"

    output_log = testpath/"output.log"
    with_test_process(bin/"hf-mcp-server", [:out, :err] => output_log.to_s) do
      # The first `node` launch on macOS CI VMs can spend 20+ seconds in dyld
      90.times do
        break if output_log.read.include?("Failed to authenticate with Hugging Face API")

        sleep 1
      end
      assert_match "Failed to authenticate with Hugging Face API", output_log.read
    end
  end
end
