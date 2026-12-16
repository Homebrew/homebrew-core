class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.4.0.tgz"
  sha256 "71ac505047816a683e4f32ec1b17bdb659e8674dda730fed708fbd9967f405df"
  license "MIT"

  bottle do
    manifest_sha256 "7f02aa2eb385bf5683dce6ab6ff9ccdba2b5b799075f109751f79690658be50d"
    sha256 cellar: :any_skip_relocation, all: "305e491b75389e15077d14e2d421845313cbe260896fb1057bd108f3fce1f2ca"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eas --version")
    assert_match "Run this command inside a project directory",
                 shell_output("#{bin}/eas diagnostics 2>&1", 1)
  end
end
