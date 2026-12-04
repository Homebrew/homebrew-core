class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.8.1.tgz"
  sha256 "1cb6a568ac1c665465f456c39356034b9f2f96ab9311bbb3096b936d6bfee9d5"
  license "MIT"

  bottle do
    manifest_sha256 "fc39dda34de6ceb9cfd96e01676566a5450c20d0bf5ab3853da2d13a71e920d1"
    sha256 cellar: :any,                 arm64_golden_gate: "d6f9fdd4430cd4542246f951fdac12bc57ad8afbed0cc7880c0989ef98c594ba"
    sha256 cellar: :any,                 arm64_tahoe:       "72fb8c8b5175e5c4aa17754500ab280c412858adffb0e7f0e78bd4102ef18f95"
    sha256 cellar: :any,                 arm64_sequoia:     "a8abb57f4f71263ab6575d864c1274a905055125f7fbdfe6ca43abf2cd28b606"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a1f4f34d8240476063075fe910d2bb05de56bf89f2b239024449dc9626c090de"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "75cf92618ea9c5f8613c459a9d1c5b5e7bff43a78b853b0994f77b74cfe62ae8"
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
