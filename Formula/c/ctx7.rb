class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.7.tgz"
  sha256 "78e0c44aa7935c3a27065755e0d994b9066b00ac921950bfc2737c3594d31b40"
  license "MIT"

  bottle do
    manifest_sha256 "36395d370fd15b18a9d7ebf01ef40badf0d9e03de1f30e0b0f8e95c04858c80c"
    sha256 cellar: :any_skip_relocation, all: "a686518c58259959ea640c88012b77805e3ff147e1a6896ef1af1c5b39d9a5b2"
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
