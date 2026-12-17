class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.8.tgz"
  sha256 "fa0a7aa7e33979d217a5ceaf638754110e247ba20eee0d424fb68a0c9fc0b36e"
  license "MIT"

  bottle do
    manifest_sha256 "1c288bf0dd41fef4e6b4016278bae639926aa60618992040ace807a3d0b2e445"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "785ffc415469639fd650695287aa488bf5904ea5137b210af1b64b2d97b53d79"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "785ffc415469639fd650695287aa488bf5904ea5137b210af1b64b2d97b53d79"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "785ffc415469639fd650695287aa488bf5904ea5137b210af1b64b2d97b53d79"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "269767258470fbd1a60fe75c4595a2321d5ec83b83f3159dd870d31e7a7a3fef"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "269767258470fbd1a60fe75c4595a2321d5ec83b83f3159dd870d31e7a7a3fef"
  end

  depends_on "node"

  allow_network_access! :build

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
