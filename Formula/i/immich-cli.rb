class ImmichCli < Formula
  desc "Command-line interface for self-hosted photo manager Immich"
  homepage "https://immich.app/docs/features/command-line-interface"
  url "https://registry.npmjs.org/@immich/cli/-/cli-4.0.1.tgz"
  sha256 "b80eb3f259f415cf0eaaa0fa299debba31a195c1f665b7e3982328bac1fc2ad9"
  license "AGPL-3.0-only"

  bottle do
    manifest_sha256 "725ce33dab04e5c1adf6797a9d3f24727c2b7f64ee2eb00cda06549cd47ee5f1"
    sha256 cellar: :any_skip_relocation, all: "07cacf1e3acb4fc87098edfacf73f07fb5a5875892bdd55daac383f8a343022b"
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
