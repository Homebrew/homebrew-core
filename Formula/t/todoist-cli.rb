class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.6.3.tgz"
  sha256 "db959f832f0eb78828505607981840b4bfdd64c4dfd06d86278c182b726d8455"
  license "MIT"

  bottle do
    manifest_sha256 "0adb1c87302921dc0a6721bca3dc835ef924270e3bb64bc230471c8e39b683df"
    sha256 cellar: :any,                 arm64_golden_gate: "f836b9782882252b5cb334615161f7fe3c015864d247bbdba61a8b99d87a8bf8"
    sha256 cellar: :any,                 arm64_tahoe:       "336905b4a583bec0586a37c46b393d1647e58f9fc91234e86471c2a823ac7bea"
    sha256 cellar: :any,                 arm64_sequoia:     "15d39bb550722817cc9c2e36ee7600dfb273ed0eb995193bbd52f50eb1e34690"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87920783cf3c2e0ed310b1bbe6ea1c61a031d5ba3c14bdd4678aa78a10659a44"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "205900d064162bc98ab23239eee6a1ff1e8433ddbd83b837868d087a1729e08b"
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
