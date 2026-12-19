class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.5.tgz"
  sha256 "fba4b96468b5a1f778cb5e8e00abcacd4e80f1f828c1e36317163c2ba2ac86c9"
  license "MIT"

  bottle do
    manifest_sha256 "81664c292f98ad544f6ef2cd174913cbb7d5c20880010c0014298d97261a6941"
    sha256 cellar: :any_skip_relocation, all: "ad6361f3fe4cd481b634e8ddced073b1ae6a4a65346eebd45d0c569592c9cb56"
  end

  depends_on "node"

  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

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
