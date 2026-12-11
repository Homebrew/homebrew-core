class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.2.0.tgz"
  sha256 "50a68624928b2bf3b393e4402457fa16becd24cc48cea1efeeb0ff51692633a1"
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
