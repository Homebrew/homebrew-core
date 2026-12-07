class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.9.4.tgz"
  sha256 "6540ecf6e522d57729bfd18b09c4bbc7410f435cf037c0e29be7a0e2897dcf02"
  license "MIT"

  bottle do
    manifest_sha256 "1a31f83a6c975d38ac0bb5d562bf811f5f61a3dd0eeec75de7d60049f57381c0"
    sha256 cellar: :any,                 arm64_golden_gate: "a240834f78c741106a12280c7cf201fa58bff4ddf09bff4c3425f57e87bd8c61"
    sha256 cellar: :any,                 arm64_tahoe:       "9a0f8841c4563516a9c16aac7cd634a054333238ed6e3e0cf6553e22a9e2f81d"
    sha256 cellar: :any,                 arm64_sequoia:     "af980b17e603013bb6b4266d62cba78060d0bebb20eb11b2037c6ca7c95224da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b42dee9a273583e51ef9524fd142f285480df7bfaa6ce0d84cc35a748798fe2d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7e0b2c0ca0783aa6d111f879a3baebcbedc20e73748697472dfb55a687d3ef82"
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
