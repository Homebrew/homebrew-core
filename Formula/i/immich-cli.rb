class ImmichCli < Formula
  desc "Command-line interface for self-hosted photo manager Immich"
  homepage "https://immich.app/docs/features/command-line-interface"
  url "https://registry.npmjs.org/@immich/cli/-/cli-3.4.3.tgz"
  sha256 "217bcfd4fdd61c9b3940f6f23674ca857efd746b10cbe5fb5c5ee8d70685bfe4"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "4f3c12a693f08cd441002a4af4ac4fc071bb1d257c0e301abf856713d0a5964f"
    sha256 cellar: :any_skip_relocation, all: "c1670abe8c2017c9017ac8de5c7b4c2677d59b8978d1e37d2ea6e660ada3af3d"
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
