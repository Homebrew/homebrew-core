class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.5.tgz"
  sha256 "dedae1f1c50ee2e82bd839a5e9e6240dd53685f51544d9ae8781139a36fa5b09"
  license "MIT"

  bottle do
    manifest_sha256 "e4acff698c55e9a3e7378f5e506239fae7b4d16c865ef443ce62ac26b0207b8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbc14ab0336800eb66b169c8ebb338023935642c3d36f0d1da6c455f34f2e424"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dbc14ab0336800eb66b169c8ebb338023935642c3d36f0d1da6c455f34f2e424"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dbc14ab0336800eb66b169c8ebb338023935642c3d36f0d1da6c455f34f2e424"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9fd86e18e5a247bfe52263146871147f83419896b71d0befb6c7cd793ef95407"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9fd86e18e5a247bfe52263146871147f83419896b71d0befb6c7cd793ef95407"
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
