class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.1.tgz"
  sha256 "ca1c4895d36fe23e0e1fb2ff9911715208ae8222f6794a60d39db5f896a6ad97"
  license "MIT"

  bottle do
    manifest_sha256 "5d173ef48d9e0c68c77e47417535a97c39f6eaaf91cf0dfb510a49dd53a8973a"
    sha256 cellar: :any,                 arm64_golden_gate: "2fa96e6954a550c73ac3edd9ee7549dcd0227c53d00b74f4edefd26832f4841c"
    sha256 cellar: :any,                 arm64_tahoe:       "f1a549bf074e9c4a412d092c8c6e0725c1e35b4c818392c8fe18490a23737d63"
    sha256 cellar: :any,                 arm64_sequoia:     "744cc4135df2543dd7b0ac26290c3a253cfe3d394e8ae8373e9e700a2a3a9b9d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "82bbb76a551744929a101df98c1a986d136ac2a385f04824cd55079ad439b5d4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "84f7176c12737a45e9b82d5b02047458bf1959cb9ca58458bfd8dd67e3d4291e"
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
