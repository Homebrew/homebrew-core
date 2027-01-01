class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.2.0.tgz"
  sha256 "53772536e2c970f516f3a52adc4198b592dd1f2d995dd8de47c48df3a73af83e"
  license "MIT"

  bottle do
    manifest_sha256 "304f031ad2a28e569581ecf6af1370ea2c5c5fa03f02877f910fd422cf443519"
    sha256 cellar: :any,                 arm64_golden_gate: "bed93fe695d9002eda77a9871e1921ebf3e89c32f12c36caa22ffd9992ae52de"
    sha256 cellar: :any,                 arm64_tahoe:       "b0f299cd8daf60e08e0e3c4e95f25b14905a7cf18f6440810d2e9840158d1d9d"
    sha256 cellar: :any,                 arm64_sequoia:     "c49bb469a5b7743b0a82dfa3e771b18900c28a9ba7ad621161bc93c9a499e237"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fbe266dc8cc1490a70cf6c890310c6fda699f523d04fdd2844b57689678c8052"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "243a3af5170ff2badf0d77e10093fe3a8ceb48b4d506ee5cf9972c1d8acc53b4"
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
