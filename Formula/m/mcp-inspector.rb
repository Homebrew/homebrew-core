class McpInspector < Formula
  desc "Visual testing tool for MCP servers"
  homepage "https://modelcontextprotocol.io/docs/tools/inspector"
  url "https://registry.npmjs.org/@modelcontextprotocol/inspector/-/inspector-2.18.0.tgz"
  sha256 "5fbd86948895e66282d4ea685835ffcdbbce0ff8d4abdcc2e4c722fc66f66e6c"
  license "MIT"

  bottle do
    manifest_sha256 "b4caa2a62d52bb1465871ddda2614ddf6ba783facf0ab6ac0f492b5174bcc8c7"
    sha256 cellar: :any,                 arm64_golden_gate: "f31e1ae7815391f9910cded41c27b90dd59098d82498da39ed017145cbf0f1f3"
    sha256 cellar: :any,                 arm64_tahoe:       "cc9ebce6c5ada8dcdff01c97d569212578be9e7eb3960644def3b02bd7b537b0"
    sha256 cellar: :any,                 arm64_sequoia:     "7d452edb3dd7a2f4aedb59c29aad4e15f602e172a9a90039fc8cea8f1715a2cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cc4b0c69b0057ae9182dc74c9925ccb3c9495b256924ea7c8acc96b993399b61"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b237338158f0b5672a0c4f8269e3f1519044ba4cdbb0933d733df2a96ea0716f"
  end

  depends_on "node"

  on_macos do
    depends_on "cmake" => :build
    depends_on "rust" => :build
  end

  resource "rolldown" do
    url "https://github.com/rolldown/rolldown/archive/refs/tags/v1.2.16.tar.gz"
    sha256 "4caefdecedcba5a0c182fabe4d51f72dac72358b31ee0df6f1ab5be0d81ec5d0"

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
