class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.10.tgz"
  sha256 "a56df1e00ca1ac40ccdb3c661273f4dc13081a808c68f3a66d4546b59d79ec1f"
  license "MIT"

  bottle do
    manifest_sha256 "10636d38d07495c6e50811010d015c42616e1e211cb1c200aef08ffe0bf826f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d08227c54b94b7043ee26a5480050df3d7fdba39a05253e9857af891af7dd89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1d08227c54b94b7043ee26a5480050df3d7fdba39a05253e9857af891af7dd89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d08227c54b94b7043ee26a5480050df3d7fdba39a05253e9857af891af7dd89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab8599042f46ff9bc1915bb813c870dc725d64a496bf57f7ba6cd92767c6c871"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ab8599042f46ff9bc1915bb813c870dc725d64a496bf57f7ba6cd92767c6c871"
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
