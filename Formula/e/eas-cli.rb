class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.1.1.tgz"
  sha256 "0ff835b6234d8110ef4798823a06db3f3655a312a97be42361bfdd3bf500f0c6"
  license "MIT"

  bottle do
    manifest_sha256 "4d0e8ed9786b45a148070106b3a109b894962ca5564e46c52d66768a55d4c331"
    sha256 cellar: :any_skip_relocation, all: "93854331c45724b48b75e4a81cc257e2842e8335304120b1e95c55184b534c9a"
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
