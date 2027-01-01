class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.12.tgz"
  sha256 "cf85399969762388df16c08c02e106f1009bf0d2dfc3600c20c102c8dc73f406"
  license "MIT"

  bottle do
    manifest_sha256 "da84fa9bc4c263d0b2004475307930a147a4d323ea5b15d39582e640bb49055a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50917210ecabebcc4a100dadc069a3835f30a59e607ab1f3d8856d99cf9fe849"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50917210ecabebcc4a100dadc069a3835f30a59e607ab1f3d8856d99cf9fe849"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50917210ecabebcc4a100dadc069a3835f30a59e607ab1f3d8856d99cf9fe849"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ffa27141bf69168624f51f053f3a9cc788bd530453509a1e44e760a5326d9f10"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ffa27141bf69168624f51f053f3a9cc788bd530453509a1e44e760a5326d9f10"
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
