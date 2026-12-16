class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.4.tgz"
  sha256 "d8dc62a4e9d7ab2b6437715f5a1caeaa449e6d257a4841604a6e727c44cb9b67"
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
