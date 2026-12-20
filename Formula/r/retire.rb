class Retire < Formula
  desc "Scanner detecting the use of JavaScript libraries with known vulnerabilities"
  homepage "https://retirejs.github.io/retire.js/"
  url "https://registry.npmjs.org/retire/-/retire-6.1.3.tgz"
  sha256 "4d4c57da4e6858cbe7052c67219e725f1b5be5771a5375b617fca7515998b969"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d4128f7c40c70ab0ef5fee0ba35e0a97168582485f0b3bf5e7676aeb9ee3f662"
    sha256 cellar: :any_skip_relocation, all: "8068be3444b98e6f2814968bedb5e6e7dea7ff778497fd614038206bc01ce532"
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
