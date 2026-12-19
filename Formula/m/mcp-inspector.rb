class McpInspector < Formula
  desc "Visual testing tool for MCP servers"
  homepage "https://modelcontextprotocol.io/docs/tools/inspector"
  url "https://registry.npmjs.org/@modelcontextprotocol/inspector/-/inspector-2.20.0.tgz"
  sha256 "6b7025dbfbc8ac6618277d5a96f2c574adce1c418ab4e30eb5d741a408d78bc4"
  license "MIT"

  bottle do
    manifest_sha256 "affc4bd7389d3ce39b00fa8c2084f94bf57cdc664ed21dfe9f7f045012c4220c"
    sha256 cellar: :any,                 arm64_golden_gate: "42712810e875b395f7ba695d842ac6dd17332b8d3f695ead9f1712835304741a"
    sha256 cellar: :any,                 arm64_tahoe:       "4afafc716f781a38ac3920dc327e7773f18c1d7f634aac31ede78ab259f552b3"
    sha256 cellar: :any,                 arm64_sequoia:     "dce6ad0848fb55faf676805b1656ca4270faed87c288eb9e43eaff1871db93bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "938c6d99316f35651a410458b1157ac75a9f1b0d26887c179a3a7ac7c9a644c8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c30c9f08a88a4b7edd6506157e90d7af0d384e473fcde8079f06f18d988cd597"
  end

  depends_on "node"

  on_macos do
    depends_on "cmake" => :build
    depends_on "rust" => :build
  end

  resource "rolldown" do
    url "https://github.com/rolldown/rolldown/archive/refs/tags/v1.4.0.tar.gz"
    sha256 "9cc37c01f151c45b3c7bd207b524294129f4cf3b72cdfef4411b6e8b99b78d52"

    livecheck do
      url "https://raw.githubusercontent.com/modelcontextprotocol/inspector/#{LATEST_VERSION}/package-lock.json"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :json do |json, regex|
        json.dig("packages", "node_modules/rolldown", "version")&.[](regex, 1)
      end
    end
  end

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.2.tar.gz"
    sha256 "b461a450df324a73219c6352186b95e4501b3f9099b876b023c9cdcf1d8cbf9d"

    livecheck do
      url "https://raw.githubusercontent.com/modelcontextprotocol/inspector/#{LATEST_VERSION}/package-lock.json"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :json do |json, regex|
        json.dig("packages", "node_modules/@napi-rs/keyring", "version")&.[](regex, 1)
      end
    end
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    node_modules = libexec/"lib/node_modules/@modelcontextprotocol/inspector/node_modules"
    resource("rolldown").stage do
      system "cargo", "build", "--lib", "--release", "--locked", "--package", "rolldown_binding"
      dylib = Pathname.pwd/"target/release/librolldown_binding.dylib"
      node_modules.glob("@rolldown/binding-darwin-*/*.node").each { |prebuilt| cp dylib, prebuilt }
    end

    resource("keyring").stage do
      system "cargo", "build", "--lib", "--release"
      dylib = Pathname.pwd/"target/release/libnapi_keyring.dylib"
      node_modules.glob("@napi-rs/keyring-darwin-*/*.node").each { |prebuilt| cp dylib, prebuilt }
    end

    deuniversalize_machos node_modules/"fsevents/fsevents.node"
  end

  test do
    port = free_port
    ENV["CLIENT_PORT"] = port.to_s

    read, write = IO.pipe
    with_test_process(bin/"mcp-inspector", out: write) do
      sleep 3

      assert_match "Starting MCP inspector...", read.gets
    end
  end
end
