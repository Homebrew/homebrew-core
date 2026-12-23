class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.0.3.tgz"
  sha256 "6c42d6b185d3810b8d4d79140938761865e1dea458e4ab65698feff553e831fb"
  license "MIT"

  bottle do
    manifest_sha256 "31e9d0b964bd7c97c4ee655f8443a6e795203847519fd85f751e60f5fd6ad37e"
    sha256 cellar: :any,                 arm64_golden_gate: "82c09da798c8ba8fc5eb88fa1074240c87ec1410eae2925ecefc43e606476f06"
    sha256 cellar: :any,                 arm64_tahoe:       "9c2e98075801af018362a30656b2bf77492afe76ea1a743dc417a7f156020d87"
    sha256 cellar: :any,                 arm64_sequoia:     "383b90ae954b172998d40c57f6303765881fc102e8b4c645fd71e68389654ced"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a801abce089f9414f8cf73706e28c534c0a480eee38e08d1881994423a0c892"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a757b23fb36afef74494984e1b911d9b43d5a021d3da4fd778af04717be98c05"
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

  allow_network_access! :build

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
