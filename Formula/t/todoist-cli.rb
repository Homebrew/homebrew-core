class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.0.2.tgz"
  sha256 "a35f70f1c42effb0f27b25fa363d45ead96c64b93e636759a22b1f425ef27dd3"
  license "MIT"

  bottle do
    manifest_sha256 "1371faa0db1cd01e16e036b9fcb929bd86cc4a8f7f15660fd9765be896732cfa"
    sha256 cellar: :any,                 arm64_golden_gate: "92c05cfce97a8be89a515fb01dc10700c35e4f9f19f56521ecca47a8e7484308"
    sha256 cellar: :any,                 arm64_tahoe:       "4110d89eca2a76f2b78bb22a462fc54708c10d0e519bb54bc99b6609c241bed0"
    sha256 cellar: :any,                 arm64_sequoia:     "e8f675e1ebaf108889e3f1dd4e4e08a47af13509cf0dd99508efda5269bbf97b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f0c95b315757bce83bc54caca2219eb4e678de3895901c3cb66f18c40505f036"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d0c42a5cb4de71192beae3f506577682d941ef153ffda604be5cca93b67b94da"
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
