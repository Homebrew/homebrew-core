class HfMcpServer < Formula
  desc "MCP Server for Hugging Face"
  homepage "https://github.com/evalstate/hf-mcp-server"
  url "https://registry.npmjs.org/@llmindset/hf-mcp-server/-/hf-mcp-server-0.5.10.tgz"
  sha256 "a56df1e00ca1ac40ccdb3c661273f4dc13081a808c68f3a66d4546b59d79ec1f"
  license "MIT"

  bottle do
    manifest_sha256 "7fc55a8ca5114c7f965001f51ca7a36441f70bf8ed2661d03422ceec57908d0d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79dd245acf5f921fc7fa138f01766661e417e75cda0b9ad21d470249503ace42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "79dd245acf5f921fc7fa138f01766661e417e75cda0b9ad21d470249503ace42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79dd245acf5f921fc7fa138f01766661e417e75cda0b9ad21d470249503ace42"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "322cc563e293c6fabaf2b4d04503de5dc62a2a85133654a29a078cf5359a8aed"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "322cc563e293c6fabaf2b4d04503de5dc62a2a85133654a29a078cf5359a8aed"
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
