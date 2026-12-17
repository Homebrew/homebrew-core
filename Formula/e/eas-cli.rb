class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.4.1.tgz"
  sha256 "1f7b0e05441738c5f85ec42863f030c7eaf2e173333c194b3c2723146a439a54"
  license "MIT"

  bottle do
    manifest_sha256 "fc1818eb6b74af68ef49b21693a61af9649b7dd317604dcbb96a0f2ff786f5b6"
    sha256 cellar: :any_skip_relocation, all: "ba3f2837ed27746d9c337c71148e585bc1f35e4156d234e72de649a25807aa46"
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
