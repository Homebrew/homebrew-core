class McpInspector < Formula
  desc "Visual testing tool for MCP servers"
  homepage "https://modelcontextprotocol.io/docs/tools/inspector"
  url "https://registry.npmjs.org/@modelcontextprotocol/inspector/-/inspector-2.20.0.tgz"
  sha256 "6b7025dbfbc8ac6618277d5a96f2c574adce1c418ab4e30eb5d741a408d78bc4"
  license "MIT"

  bottle do
    manifest_sha256 "6ba5732f0d74c26f3df37b30ed9605933962f8dbb3a2e4e7bf0714b7b8216fc3"
    sha256 cellar: :any,                 arm64_golden_gate: "c5408055f3d61efc50e84a29cc1cf71b76f3356f0cdfd9809e231912dd0d2e0e"
    sha256 cellar: :any,                 arm64_tahoe:       "1ab022b806b4800e4b6cc750ab48164ad80fc6aa808bc476838fb8905b125d8b"
    sha256 cellar: :any,                 arm64_sequoia:     "fdfd2aa274e1e7f6cee90468792967d472c5afd1a034c4148b0077514d0ad972"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b60eb97009e0c954d50b802b1f4415a1611cae4a9adad3253ef3cc70cf1166a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "85c6e99cf046b6d5e6d9507f573e7f4e65aab798546e97c676123fddb6abc444"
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
