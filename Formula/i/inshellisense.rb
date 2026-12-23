class Inshellisense < Formula
  desc "IDE style command-line auto complete"
  homepage "https://github.com/microsoft/inshellisense"
  url "https://registry.npmjs.org/@microsoft/inshellisense/-/inshellisense-0.1.3.tgz"
  sha256 "d76e23da9f489517fbf4a51e51ed910b24366a9b81dcdcf179589efd4cb1c855"
  license "MIT"

  bottle do
    manifest_sha256 "6f0dd35e78b8f22e1a0153218ec326d61764430e53312ff8b4d0295a1aa15940"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e49d1f6026261f8f46f55e809aa5743a2a69272b34cd44e767c338ae48561b84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e49d1f6026261f8f46f55e809aa5743a2a69272b34cd44e767c338ae48561b84"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e49d1f6026261f8f46f55e809aa5743a2a69272b34cd44e767c338ae48561b84"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "72219665828129e044a56f08af7637d9945f9eb1453b9783a12053bd06af057e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a22b4b9b1e1a1d21d7320d9d49ed2055ecbb3de83f551f9c12ab5614990cebf3"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "inshellisense session", shell_output("#{bin}/is --check")
  end
end
