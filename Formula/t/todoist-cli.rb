class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.9.2.tgz"
  sha256 "12ad619f034b0344ec76571c359208971d960145721e7d3e291d7f7763a7f5c2"
  license "MIT"

  bottle do
    manifest_sha256 "9a5ba8307122dbcebd166d1080a9afd7a120d6b66972147bc56c7a0b40bc0f8b"
    sha256 cellar: :any,                 arm64_golden_gate: "a8b3fb112d32c9b7790121348d7a4539e25345d90981c650c0f771ba760fb061"
    sha256 cellar: :any,                 arm64_tahoe:       "ec3749e63ccb1141bbec3da6c1c7d1c9635a59c7d4d345696aa2c0f46aa3e32f"
    sha256 cellar: :any,                 arm64_sequoia:     "fb1704da81dcf64af216eb8f3813433b37ecc82e95bfe18d62053b8247176448"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1241f4cd296fbc4ab74a4f9402a972bb5d3cea2d16aea9ae3066493b67878390"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4182c2a72130f91f539e04cbfb93a7b3300250aa8d12ace7ed4a39badb913010"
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
