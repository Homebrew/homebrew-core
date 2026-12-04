class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.8.2.tgz"
  sha256 "526efea85b7a9e47fce90b880cad080aaae4d524fe3d21ec8d24c0613420c2da"
  license "MIT"

  bottle do
    manifest_sha256 "29ecdfd5be895f35f1159616317b24c760a9767f5d34694074997ba7971bb8e0"
    sha256 cellar: :any,                 arm64_golden_gate: "3d220415f0fc531c63c4818ca6a0255313b1714f65852d685367a7e7847fcc8b"
    sha256 cellar: :any,                 arm64_tahoe:       "4979da4d1a48ffa69a77b90cbee295f287e048c47fe8335663cd08daf80add04"
    sha256 cellar: :any,                 arm64_sequoia:     "c8b2d84feb86e7b8b566eecf7a6af03a9b91ae9e0a38a9142072712cce4b1b05"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c480a01803272a70f71d0e44d64f1d3ba45db5de5a13b65a31c4acd3ff80cca5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ceda6659477396a39f6f84590819ce854803dc09f74591af331f2e1e5870a8f9"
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
