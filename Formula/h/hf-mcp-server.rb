class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.11.tgz"
  sha256 "f4118ca2b929dac6bc5edc52cad26b1d25ca4ef2ef9a6bca5d6270f409180914"
  license "MIT"

  bottle do
    manifest_sha256 "ae7b7062cc6632e724cf84a2e1ab8cadaa2dc00ee2bb623fcbebbfa170e68e6b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cea9452578623244d1975478ff7c234dcf8ef4daebe87fe92095ce7b6788dd4e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cea9452578623244d1975478ff7c234dcf8ef4daebe87fe92095ce7b6788dd4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cea9452578623244d1975478ff7c234dcf8ef4daebe87fe92095ce7b6788dd4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "947d9244393a55256691cbef0d5dee9ce9b4d8ed3d2bac457d009cd05b230ff4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "947d9244393a55256691cbef0d5dee9ce9b4d8ed3d2bac457d009cd05b230ff4"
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
