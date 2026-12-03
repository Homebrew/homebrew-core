class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.8.0.tgz"
  sha256 "8977482971ff9c5b89a7cafe3839b0dad563ca198035e160d31931710dd534d9"
  license "MIT"

  bottle do
    manifest_sha256 "c810c4c793e80c843ef17050b6d990d96eea480365f13c0c5b6aeb44972746c8"
    sha256 cellar: :any,                 arm64_golden_gate: "887202ba557cfb28bb44f6a91bbc86a11d9a0c0182307226405db5a801fcea81"
    sha256 cellar: :any,                 arm64_tahoe:       "7ee946a5c5c3fe812885f82d3eaac06603333a7ac50cb2fde90a0a3d5b468512"
    sha256 cellar: :any,                 arm64_sequoia:     "97eca37fb40ce6d624cdf05cf149b5115f9cb8177e7c5002cf83594f11b3fdc7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "abe0f815f600e73e28f8e08600bce7ef776bd81258167fa69a41e290492c3c6d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fac7ccab518bd37f310adefb496c15d9b3464abcd57ba0ef40773f798b7e57f3"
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
