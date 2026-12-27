class McpInspector < Formula
  desc "Visual testing tool for MCP servers"
  homepage "https://modelcontextprotocol.io/docs/tools/inspector"
  url "https://registry.npmjs.org/@modelcontextprotocol/inspector/-/inspector-2.21.0.tgz"
  sha256 "bfd2ed668812a2eff3da1bc56d976128e4097e761bb03d710df32e67c35b6f17"
  license "MIT"

  bottle do
    manifest_sha256 "75d910e3943a19b9ed4ecba20d7147a602bc5498ac33e32b815cec59427907b5"
    sha256 cellar: :any,                 arm64_golden_gate: "8e980ba2af93816a36799a2a550f772408b51342dcb21dc91b4c7a4027abb20b"
    sha256 cellar: :any,                 arm64_tahoe:       "641659f4d093ae5c934650e7299250c807892972df103d40d46a878f0b13a13c"
    sha256 cellar: :any,                 arm64_sequoia:     "d10823a0ef273d8cd3a5389e3c8d828baa95965471fa36684198913092012a05"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd44ce3aaaaba02e806dd5720337c61b5e99e710331bfc58ff6f25652f54afc7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3a76fd8777cc305f9241ec3202d0406d8428fb35fa6b57bf0b98f0da7899840c"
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
