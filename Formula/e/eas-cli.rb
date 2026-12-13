class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.3.0.tgz"
  sha256 "7f9b2afa1177c54d3f0adc294eceee525c43868bb8a5be847cd0520305905818"
  license "MIT"

  bottle do
    manifest_sha256 "d687c71dddd3003edb3b18cbf6fc36907074e5ae2fb0a71cf3195dd3b4f8897b"
    sha256 cellar: :any_skip_relocation, all: "cf8cc674519b75af616f63cb8cacb0329fbb3831cf8e6610e932b3d12e603fd2"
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
