class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.5.tgz"
  sha256 "fba4b96468b5a1f778cb5e8e00abcacd4e80f1f828c1e36317163c2ba2ac86c9"
  license "MIT"

  bottle do
    manifest_sha256 "c713e143dc1028965f2dc2cfab50cd81e8f1cfac6627d3bcdf616e8d71da9a8a"
    sha256 cellar: :any_skip_relocation, all: "50a0b260f512341ac63e2439db3ff3e0c2703d30ff8c216ddb7f970ecf4a8f6a"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ctx7 --version")
    assert_match "Not logged in", shell_output("#{bin}/ctx7 whoami")
    system bin/"ctx7", "library", "react", "hooks"
  end
end
