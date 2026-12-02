class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.7.1.tgz"
  sha256 "9fb7d8aa67d3237b116d37b6160ecbbd39993702531b069fe355ec28158b211a"
  license "MIT"

  bottle do
    manifest_sha256 "7d4a7c909c6aeaac21e1f1b36ea14a8652d87f401701037f46d5ee79265d1ca8"
    sha256 cellar: :any,                 arm64_golden_gate: "5595fe00d8030b7a2cb05054d1f2e4fb123b3f37c3c86460ffa7726700c64e61"
    sha256 cellar: :any,                 arm64_tahoe:       "5b9f7dbabb4ff2e4e49caa9dd9184c02b334730598325839a9395b4f4c287206"
    sha256 cellar: :any,                 arm64_sequoia:     "b7fb4ab683b6d69ea5adac19f4edd93d424fec20548d78bb884c30553ecb665c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0aa10ad6375944cd309a11fffa730fa8b87c039ae161d4e2f3c932a2c4a298ea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c63b575f4bc259cfacd8ff96cea3823969afd32769562683593b5a72846dbfaf"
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
