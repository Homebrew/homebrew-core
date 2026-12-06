class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.1.1.tgz"
  sha256 "0ff835b6234d8110ef4798823a06db3f3655a312a97be42361bfdd3bf500f0c6"
  license "MIT"

  bottle do
    manifest_sha256 "a8f5ea929a440fb915f4fe1500f6cbbaa65afa137db379f437e0b8f4bb228250"
    sha256 cellar: :any_skip_relocation, all: "39956cb4c0b37e66960fa6bbbc43ec830ce8fbd5f12e2fdb7e060e661ca5409c"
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
