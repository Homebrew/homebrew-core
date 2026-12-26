class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.9.tgz"
  sha256 "90c32ad0c7a005c71591c036b560bedd2952593aefeb36344e46fbbbc042e09a"
  license "MIT"

  bottle do
    manifest_sha256 "5af99675f8e108d73b3738a23ec714c4f4a3671548b6d60a0bb687019e6ece45"
    sha256 cellar: :any_skip_relocation, all: "18dfb8a202dcb5d1845924de9b45afacd1b993177f0215ac109ffc0b09728c57"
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
