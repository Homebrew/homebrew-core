class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.0.tgz"
  sha256 "994902f1ab51a5277ddc89b24814e2cfca3b34e1d16f9e187ff0892cf142e545"
  license "MIT"

  bottle do
    manifest_sha256 "8210986b5013f30eb11c140a65ffa7296f1d874e7630d91411ebed2fd67da5fb"
    sha256 cellar: :any,                 arm64_golden_gate: "7ac21899bd3b145aa0c24dc5f5d149b24fe70eef7d7c2c69d174de5bed102710"
    sha256 cellar: :any,                 arm64_tahoe:       "df3dcaa3a74bd4d8ac26870971df385dd117fa024a14db7d56766250348aa861"
    sha256 cellar: :any,                 arm64_sequoia:     "d6232e1285f6b2003dc85a8268f1f8c2ce4d4290d0a8e3629936fe60b7c65415"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ef55448c959bb68442192ee1cffb0305f93896a4cabda1f1b86ead6ba94d38f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ba87179f87ffddd0d0bf28f6334f59077c464bbe4e5980433c64332ca342cf56"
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
