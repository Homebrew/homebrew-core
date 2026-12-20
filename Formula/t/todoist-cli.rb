class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.4.tgz"
  sha256 "19da83a541a930618b38f39fdaf189ca8f6059cc8f8af3cbf3a59f53d63728ca"
  license "MIT"

  bottle do
    manifest_sha256 "65b381b1a508321252f8fa1d14e97a131d60125d785c08c13f39738de5f7c7a9"
    sha256 cellar: :any,                 arm64_golden_gate: "18f8f22aa8a41ae958e768495a62e7e648825e531ff6d8de407dd1e91a8278e5"
    sha256 cellar: :any,                 arm64_tahoe:       "e62c16eca56ea3ffa9bd15958c81496af352b07a08539ff2303378783292727a"
    sha256 cellar: :any,                 arm64_sequoia:     "7b115174b1af6a7c06fcfbed096d6410f4ce76a6232bbc6a8ead095ac206df38"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b77fe564e3be411d34d99f7e3e2c0c2e6109e27115482748a9685fc8f6a79f57"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e2a2028f3a7cf8c8f0d077dc30156c1759ab157e8de9d888ed0abaf0ac2fb813"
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
