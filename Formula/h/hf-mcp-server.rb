class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.7.tgz"
  sha256 "8ba7dd2ce3bc4fc46d27658cca5e522af9b10fe78b6d92d408469a4b8ac4177d"
  license "MIT"

  bottle do
    manifest_sha256 "44e11776da9623ab264c8ea9a24b439e3c46d200b3b7f1a981d6266b8766033d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "98a64d10f493f24a5c28b04561ed6ac7e65b377805edef662be330c17b9cda29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98a64d10f493f24a5c28b04561ed6ac7e65b377805edef662be330c17b9cda29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "98a64d10f493f24a5c28b04561ed6ac7e65b377805edef662be330c17b9cda29"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3c6723c2f8a9728fa1481e110c3a0a07eac17dbf9b7b13911b43d9c7181f1443"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3c6723c2f8a9728fa1481e110c3a0a07eac17dbf9b7b13911b43d9c7181f1443"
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
