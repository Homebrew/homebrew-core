class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.1.1.tgz"
  sha256 "6c4e1ac8469f276b19eb960562a3841d4e88ca2e6c24a41e18e50beb607ecb10"
  license "MIT"

  bottle do
    manifest_sha256 "6fd14dbb065a8a6d3cc48845790e52b5258d9cd841dfd819d5304c7db6011097"
    sha256 cellar: :any,                 arm64_golden_gate: "9aaa6b9e1f99795b4a6ac078f3e5ab00bd1be11599508007f918a6f37fae00c2"
    sha256 cellar: :any,                 arm64_tahoe:       "b0edf8e150dfc3cf7a3b6d651963ac38c6bbed9c60a466a0232a17ae077af689"
    sha256 cellar: :any,                 arm64_sequoia:     "6e60bc4ca698925cd11c24c941e2238cd8142b84d6cd94bd9ddf7bfc073b6d07"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ace7db65a912b0b868ffa7ba3395eabf7bdc4e06f7acf4ac7db61d7796d5f165"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c9d97845abf60f5065a87a54705bb08c617559423744446622fb41573a27e0d7"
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
