class ImmichCli < Formula
  desc "Command-line interface for self-hosted photo manager Immich"
  homepage "https://immich.app/docs/features/command-line-interface"
  url "https://registry.npmjs.org/@immich/cli/-/cli-3.4.3.tgz"
  sha256 "217bcfd4fdd61c9b3940f6f23674ca857efd746b10cbe5fb5c5ee8d70685bfe4"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "bf7260eb4ce44577442a2d56bcbf208be76aa9caebe0db49596c79973db66bd1"
    sha256 cellar: :any_skip_relocation, all: "63213e7c89a37ac1eb2038dd03273533a78925130b5b4d5a5362cb4d4abccb34"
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
