class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.0.tgz"
  sha256 "994902f1ab51a5277ddc89b24814e2cfca3b34e1d16f9e187ff0892cf142e545"
  license "MIT"

  bottle do
    manifest_sha256 "d7f80dcb4613830afdcb74b5de0e7fc85df39c5d2421e4f7d311dac232b49a2c"
    sha256 cellar: :any,                 arm64_golden_gate: "4bac42bf45aacaaac2a06b1d8cdb90474bbf14cd6e26421045f3b5fde0c0e242"
    sha256 cellar: :any,                 arm64_tahoe:       "d462e4e0912b54be6ac2e1abacdd83fc979cbde6b52c277d27077749d2c526ec"
    sha256 cellar: :any,                 arm64_sequoia:     "231bc650d46c7f1171d4ede35aab4d52f70e30fa1981ae5497faa9f024c62219"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cd52111a47ed40237f038084d05419e38a6e696a03d06ab23cebf76a2b864bd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7961186ea3addf9c2981494735ac196451120cd77494fcbf5d4a8aeef1070fd1"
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
