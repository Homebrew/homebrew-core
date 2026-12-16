class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.4.tgz"
  sha256 "d8dc62a4e9d7ab2b6437715f5a1caeaa449e6d257a4841604a6e727c44cb9b67"
  license "MIT"

  bottle do
    manifest_sha256 "46e30f5b5b036c240ae60d14c3ba97261d090b27ec0f1aba23ab19ccee8ad8e9"
    sha256 cellar: :any_skip_relocation, all: "b3bec54655c8e8221ffbf189a766152298f8f537f153b3cd4bbfc08105c7472b"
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
