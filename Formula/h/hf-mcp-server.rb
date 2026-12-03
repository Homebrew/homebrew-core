class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.2.tgz"
  sha256 "0bcc7093b3f0d21d92a27bb60d42a2056c599d9ddd2d0d3c32c417a1ce31d3b0"
  license "MIT"

  bottle do
    manifest_sha256 "8a9fcf67ba68183aef0682cffb469ca7acc729f0432c461b6ba3346b84c5efbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3854a5beffb64f842247a706c0830f312a2f7d17e9a812ea25d02f461396bf1d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3854a5beffb64f842247a706c0830f312a2f7d17e9a812ea25d02f461396bf1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3854a5beffb64f842247a706c0830f312a2f7d17e9a812ea25d02f461396bf1d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d36f54def6d3fdbce646642dce0dc34c010f502b2b98596072a4cc3e7c5cb2fc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d36f54def6d3fdbce646642dce0dc34c010f502b2b98596072a4cc3e7c5cb2fc"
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
