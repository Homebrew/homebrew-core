class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.7.4.tgz"
  sha256 "fd79567e86e4c2224b953f9198aa95aa6a30655d47508f6378e7a3efd89db03a"
  license "MIT"

  bottle do
    manifest_sha256 "a84cb4701fb89395ef3974bfe09b4b1ec6b42113ec71d52c1f61e6f86dd0f769"
    sha256 cellar: :any,                 arm64_golden_gate: "aaabec6332e1408d1679b2d4ed9cca90dc5d434594d28bc3a2a8a69a10a5f86e"
    sha256 cellar: :any,                 arm64_tahoe:       "8f4a27c8cd621829d5b3fd1f15787c298154aa19f0fe88a495465acbed0198a5"
    sha256 cellar: :any,                 arm64_sequoia:     "e5e80a5c60eae628ac6f5973c46001e44100ffe6f1047699d5fe62c14ae43fdb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cc71b0ef5595732d56266e1ecb09135fba5907776b7aa7dc87099dcac4b17f5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1f4487ad09286cbd96c53c81d4378ebe46bf394010ff9251ad4093b01788b5c3"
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
