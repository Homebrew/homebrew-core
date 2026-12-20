class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.0.0.tgz"
  sha256 "72e8d806d57eba6ea864713c887ab333c20e3d597c0c989188149e852f00893b"
  license "MIT"

  bottle do
    manifest_sha256 "0aab4d868d60438d868b84a6439a21b408becd8ba18234ec93526440f60ff455"
    sha256 cellar: :any,                 arm64_golden_gate: "2c4c472f730e66fa461bd1742357568239c58158268ca8601b34e202ccca14ce"
    sha256 cellar: :any,                 arm64_tahoe:       "9ce434b96de70ef3a1cd8ae2a66f27feede86237775ab1948610d91b6e25da64"
    sha256 cellar: :any,                 arm64_sequoia:     "851f872bad8eb8d837945e23f2a6d2fdfdf94ac54c3475c4e3e3b5e027d761f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a06af634d91c4bc0b8c29e90cf240603bb14d626dcbd6a811f53c8e2aa0ceea4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0561a67d8d12dcaf48a2dcd3faa30639e6b05962d970dac27a3385a34aee38c2"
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
