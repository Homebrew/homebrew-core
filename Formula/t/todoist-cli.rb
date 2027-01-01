class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.2.0.tgz"
  sha256 "53772536e2c970f516f3a52adc4198b592dd1f2d995dd8de47c48df3a73af83e"
  license "MIT"

  bottle do
    manifest_sha256 "641c0744d5fec71a1e5ccb4c041f5ecc3f894f65690d2d5640763e33296bb345"
    sha256 cellar: :any,                 arm64_golden_gate: "8056c31d31ac167e644b1092821edb580a26bf47fb6e11de30e53dd0b619d0cf"
    sha256 cellar: :any,                 arm64_tahoe:       "0904a58d932332fd2bd71f06dc68b3e55980f9d748efeeb61ed2b8afea209307"
    sha256 cellar: :any,                 arm64_sequoia:     "bbf3e4bc23b901d21efd121cf734f675efd561c3572f00665a5be40d09a33f43"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c399f1c230f3c4a8d2e57bd3587b26ccb5e22045e6eaad788a970b439131477c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8f932240f5f0c08345db59a766fb5990656b26dec548fa98d9efb9f58a50ed34"
  end

  depends_on "rust" => :build
  depends_on "node"

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.3.tar.gz"
    sha256 "e5e626dacf2a3d5474258e12a90d642631b8aa768c691def81384efd3293aca8"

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
