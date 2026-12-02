class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.7.1.tgz"
  sha256 "9fb7d8aa67d3237b116d37b6160ecbbd39993702531b069fe355ec28158b211a"
  license "MIT"

  bottle do
    manifest_sha256 "451cac802defd5c95c3a61c473e9720cb3781cb53407388d122a166171139aee"
    sha256 cellar: :any,                 arm64_golden_gate: "84a5d788c7ed335a3b28116d6fd5977edb8a65079981a6f5c5062a52e3085861"
    sha256 cellar: :any,                 arm64_tahoe:       "f6c7a24db14f873b574aacc1d4a9c212ddf8cefe8af024dda924760fb1dafa58"
    sha256 cellar: :any,                 arm64_sequoia:     "8fc5849d8c4393df40e85b26fa34255fb8acdbf0855a01a379db4bbcef66b6f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cf4f4a622b9df58f87bfe2c2c822a0ec844cc032976278ecf8616fe8596f93c2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "220a73fbfe5ddca6d3b7f7dfc33476f3bea65dc5fa05e591f769cee647ef6ba7"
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
