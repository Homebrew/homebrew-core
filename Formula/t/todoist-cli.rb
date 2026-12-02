class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.7.3.tgz"
  sha256 "ece81d50133dc2e36e2631cdfdee14bb17302ad0f3553b75ebac6fec2f4ed45e"
  license "MIT"

  bottle do
    manifest_sha256 "9b163a844355ba4f1839921bc43d3c0466aa813d0f4b42b3dfdec13540fbcef2"
    sha256 cellar: :any,                 arm64_golden_gate: "da88a1fc0ce68f97cd80789d34972c84832aeb8e6017befdf77ab19a1f56af13"
    sha256 cellar: :any,                 arm64_tahoe:       "a61a4b21a9bfd96d26e3ca6c1c24512e74aba81af74dacc99331ec623ea9bc7d"
    sha256 cellar: :any,                 arm64_sequoia:     "9f7b86e9372de2a60c903dda25450db7323132a694c78e64067ec58333c7635f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c131eb783cfad448de6d8dd2a1e5d0c9cbe0fa036b2a9639873cf8fe757f0fe7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5e33f4b87fc3924d5a19d33a4c7ab820051d3013e39ee903b970ce62cb9fc179"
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
