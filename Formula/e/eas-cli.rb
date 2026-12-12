class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.3.0.tgz"
  sha256 "7f9b2afa1177c54d3f0adc294eceee525c43868bb8a5be847cd0520305905818"
  license "MIT"

  bottle do
    manifest_sha256 "ef46b4ef5e1664616edf6dd3400a4ae40940c17fdccb128469c9478c8d165a50"
    sha256 cellar: :any_skip_relocation, all: "9d672daa15902bbc7e8ed94dae6d8bb793a787d6869490ede8430d6f3732a90a"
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
