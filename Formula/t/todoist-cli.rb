class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.7.5.tgz"
  sha256 "8566cf3dd0b0f37e2087dea141aa2af4c718e7f304d395376ed2e21381a07969"
  license "MIT"

  bottle do
    manifest_sha256 "78d93da7659d5710c359fe50001e937e0ceda24a0a9bdf1b9f24ee23f3292224"
    sha256 cellar: :any,                 arm64_golden_gate: "1b6be562cc79015cdf23a0acc07704809cfb89e491f3f0ab649af1374ff86cc6"
    sha256 cellar: :any,                 arm64_tahoe:       "84db5e6fdf3d81da72e69e833ba4bcf9e4c81233f19b0cd78208fd1e083779e6"
    sha256 cellar: :any,                 arm64_sequoia:     "00284afe4bae6d71bd187c26e3ac8cec9ac842bfa9347835bffb96228477c7bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa70d2c80dbdcd77739aaa7c9c232b60d4f93d9033e86d7ebd5f8b863cba2242"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "be43b49e3bdf2379f13ed2abf6cca1072dbdabe0b5793ba43fb4988340ac102f"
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
