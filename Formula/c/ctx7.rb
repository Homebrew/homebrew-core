class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.3.tgz"
  sha256 "05b0048cae23628176df37807dfd86d3155673792f2d0e943c2a8150df6ab045"
  license "MIT"

  bottle do
    manifest_sha256 "46e30f5b5b036c240ae60d14c3ba97261d090b27ec0f1aba23ab19ccee8ad8e9"
    sha256 cellar: :any_skip_relocation, all: "b3bec54655c8e8221ffbf189a766152298f8f537f153b3cd4bbfc08105c7472b"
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
