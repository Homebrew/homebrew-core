class ImmichCli < Formula
  desc "Command-line interface for self-hosted photo manager Immich"
  homepage "https://immich.app/docs/features/command-line-interface"
  url "https://registry.npmjs.org/@immich/cli/-/cli-4.0.0.tgz"
  sha256 "cec8385486e0ffec1075a6940f28bbd5b602afa0df0c659fbfff29de89423c69"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "1468824cd801ba5fe3cf39f7f097447940ecc1acae41f2daec04a1657357f2cb"
    sha256 cellar: :any_skip_relocation, all: "6b4e293b1fa1597860438e8697fd4c2b16391baba184f601c205457481247e69"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/immich --version")
    assert_match "No auth file exists. Please login first.", shell_output("#{bin}/immich server-info", 1)
  end
end
