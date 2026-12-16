class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.2.tgz"
  sha256 "2701e9e6c863a2d30876c79f744362b3c0ce025b444b62e9a631420e06fac2ad"
  license "MIT"

  bottle do
    manifest_sha256 "64501282b034fa37035c9835994e5e916e732fcf012b45fc8055a04f4bd9fa82"
    sha256 cellar: :any,                 arm64_golden_gate: "7acd50ab7fc8cc49846b92af07a18347f602708924103254dbe034c1b91beca6"
    sha256 cellar: :any,                 arm64_tahoe:       "76d646c6ee6a1ae3cabb2909c6d57e618c29fcc454ab43db64dcf1ec7f4ff1c0"
    sha256 cellar: :any,                 arm64_sequoia:     "b3facd42ab1d3a9e70f1087534c2a6e7156195597fa7bc023d7954c61a97432f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "676cf81fc5a02b229d2c706b3e24b9486a06e9f460671130145bb618008fd6b2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4129d20ca08a7312d0e1d87210e31392db853bede94e78be6e19cea23bd59a59"
  end

  depends_on "rust" => :build
  depends_on "node"

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.2.tar.gz"
    sha256 "b461a450df324a73219c6352186b95e4501b3f9099b876b023c9cdcf1d8cbf9d"

    livecheck do
      url "https://raw.githubusercontent.com/todoist/todoist-cli/v#{LATEST_VERSION}/package-lock.json"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :json do |json, regex|
        json.dig("packages", "node_modules/@napi-rs/keyring", "version")&.[](regex, 1)
      end
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    node_modules = libexec/"lib/node_modules/@todoist/cli/node_modules"

    resource("keyring").stage do
      system "cargo", "build", "--lib", "--release"
      dylib = Pathname.pwd/"target/release/libnapi_keyring.dylib"
      node_modules.glob("@napi-rs/keyring-darwin-*/*.node").each do |prebuilt|
        cp dylib, prebuilt
      end
    end

    deuniversalize_machos node_modules/"app-path/main"
  end

  def caveats
    <<~EOS
      Looking for the third-party Go CLI previously published under this
      name (by sachaos)? It has been renamed. Install it with:
        brew install todoist-cli-go
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/td --version")
  end
end
