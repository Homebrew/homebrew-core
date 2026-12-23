class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.8.tgz"
  sha256 "6a46ef11a1da1426308376f66f4bee3d77f923e1c3159b2b8f009b93506ea836"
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
