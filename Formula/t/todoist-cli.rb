class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.10.3.tgz"
  sha256 "d8679ba08b9b4d7a308b03ae8364a7febc45dd2b802c73151a4e0582e98c3d36"
  license "MIT"

  bottle do
    manifest_sha256 "a625ca0d0e332bd6a6091619fc98d36b18cdffb6e7fc18fcf3648b82b8d03d59"
    sha256 cellar: :any,                 arm64_golden_gate: "622208d6a2bb47e6eb0000049e64f63344b60d77901cfc7dae043da24d04e444"
    sha256 cellar: :any,                 arm64_tahoe:       "42ea0864294d2bbf44a643b9fb60dd7e136f2c21329192e0c4386dc455a865a9"
    sha256 cellar: :any,                 arm64_sequoia:     "73c1b8bd96f1fd537ea9b2ee4c40c52c3f14ca1e71d9726d8237acbdb37a28d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b35d81ba85c7e1dfb08b102a024a804ebdbb114294867242fadd41a99680d7bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "09720e3a1442a3577c3289986afe15c2b877a8ea6d67f70f858044427b7141d0"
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
