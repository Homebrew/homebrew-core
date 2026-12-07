class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.9.5.tgz"
  sha256 "2b467004775d7f1b611b3c7c3a4f8c49538684ce95edc4f95bcf8dac3afa184e"
  license "MIT"

  bottle do
    manifest_sha256 "ea142231b36b98b13cbf04da32b1a339735c20725a5609602bd84ced5196429c"
    sha256 cellar: :any,                 arm64_golden_gate: "9c31ef36d0a7972179c65b6b8d7ea43683246fa49eaaa5397ec252171d734130"
    sha256 cellar: :any,                 arm64_tahoe:       "9f667d95ec79a7da30b23b29e34945c758ee801652a529dd2f0e175653e306ec"
    sha256 cellar: :any,                 arm64_sequoia:     "0680e5dfb27aa8345afad123886adcd1f2c3c1e022aeefc0e1afce9da4970b6f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "06d0860f0bbf39122e3c5623c4904ae6c9516c23bceeeffd720d38865c74213f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e9e9e41a1876b6064c6123c5aef570ab10083ed5bcf4c5af5f14c79e135a95e3"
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
