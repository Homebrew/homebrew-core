class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.7.tgz"
  sha256 "78e0c44aa7935c3a27065755e0d994b9066b00ac921950bfc2737c3594d31b40"
  license "MIT"

  bottle do
    manifest_sha256 "758f849844243601301bd4894a42a0ba9a64580cfc50227d46771d768892dfed"
    sha256 cellar: :any_skip_relocation, all: "ad16a0140d741d845538aae73c04ff9d1d88b8d1b86c4d798a620742aba1ac8f"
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
