class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.9.3.tgz"
  sha256 "941142b352ea14f6c59a931e53c13c1d740f85c3c27cac0cc6183356925cf61e"
  license "MIT"

  bottle do
    manifest_sha256 "e6bc97afbb1d9a290f43f818790a21cc03def7b408473759875214733a3de87f"
    sha256 cellar: :any,                 arm64_golden_gate: "28aab619b881bcbc20fa613964130dabdcd1bd49433daff01d083f07adb9a964"
    sha256 cellar: :any,                 arm64_tahoe:       "41206fcd5a309569c65ce20d1c803a2327743ae99a5768c63e03e36b91f5c583"
    sha256 cellar: :any,                 arm64_sequoia:     "b927cd9bc7ab58008d7aaba84810cebb488bc9126518ffdc11132a7e3b8ab127"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e05f5ea27c6caca76c3c6d50250589bd97bd745f4fdb107a1c42ad189857912d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c7159662eef0ba0048781e1858760318b7afdfafafb29f661815ba20892616de"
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
