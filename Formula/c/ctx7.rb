class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.6.tgz"
  sha256 "1521dbbf8265d3fa1a6a84c432862be0c9b9c485854a1efe8308a00c3352abdf"
  license "MIT"

  bottle do
    manifest_sha256 "758f849844243601301bd4894a42a0ba9a64580cfc50227d46771d768892dfed"
    sha256 cellar: :any_skip_relocation, all: "ad16a0140d741d845538aae73c04ff9d1d88b8d1b86c4d798a620742aba1ac8f"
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
