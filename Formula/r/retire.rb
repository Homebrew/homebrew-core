class Retire < Formula
  desc "Scanner detecting the use of JavaScript libraries with known vulnerabilities"
  homepage "https://retirejs.github.io/retire.js/"
  url "https://registry.npmjs.org/retire/-/retire-6.1.3.tgz"
  sha256 "4d4c57da4e6858cbe7052c67219e725f1b5be5771a5375b617fca7515998b969"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5337249a07bd5b893266f48326c8385254455aba9d10d6be9cd7b6635942479b"
    sha256 cellar: :any_skip_relocation, all: "c2b652ec63bf3295fda5a3b9ff9cd24ce01ed6a96119836186e6a990fad47b28"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/retire --version")

    system "git", "clone", "https://github.com/appsecco/dvna.git"
    output = shell_output("#{bin}/retire --path dvna 2>&1", 13)
    assert_match(/jquery (\d+(?:\.\d+)+) has known vulnerabilities/, output)
  end
end
