class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-58.0.0.tgz"
  sha256 "5dabd064b3fa3cb4ab0469b711a3f9de6f802531a1e08284d50acf61eebdc52d"
  license "MIT"

  bottle do
    manifest_sha256 "afd4721ac1d5521370b108c7354fb6856ebc847c76c1a60f7278ccc019f9ed69"
    sha256 cellar: :any_skip_relocation, all: "8226d453f3e2bb8c27ae71bce8a9fc3e3122b0cd6e2d8841e1a0ae44c642dac5"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
