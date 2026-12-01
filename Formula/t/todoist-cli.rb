class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.6.3.tgz"
  sha256 "db959f832f0eb78828505607981840b4bfdd64c4dfd06d86278c182b726d8455"
  license "MIT"

  bottle do
    manifest_sha256 "1d897f3fd7fb25e7e3e0798eb11d35a05f8dfe9f80d9a1e2224db6b125b42d6c"
    sha256 cellar: :any,                 arm64_golden_gate: "a1005230a7d0bd09cb423f982b40e7fdcf5e99c4d51083ce798a54446ee6a413"
    sha256 cellar: :any,                 arm64_tahoe:       "d6dd5c49b6d733b2fa23be6d94062719d1e6daeb8e93b6bdfd798cd150c88089"
    sha256 cellar: :any,                 arm64_sequoia:     "b7e88863fcd79cf446a1525f57ecc5c3a001ef01a92d47cac6c31c58d7df899c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5f1c3d4be0abddf37828583c8daa61c03473b4ff03d3f4b07cc0f24c2ee71d9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2c508c09d71f85389b1b1e2f84d9bab82e4898ae356dc81bee3c86f56b2fa096"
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
