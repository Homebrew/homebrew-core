class E2b < Formula
  desc "CLI to manage E2B sandboxes and templates"
  homepage "https://e2b.dev"
  url "https://registry.npmjs.org/@e2b/cli/-/cli-2.26.1.tgz"
  sha256 "53a8e20f4f71683e18fa7f223fc61f291a1a74f0d6a05baebc6917760e11ee89"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "05a31c54c2998668a137880799b6ca065dcf90a9881c32586752d9d74930549c"
    sha256 cellar: :any_skip_relocation, all: "effb158dec238aa0a693022b884d74efd3a627d1a3ff80f7ce2914fe3aaff04c"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/e2b --version")
    assert_match "Not logged in", shell_output("#{bin}/e2b auth info")
  end
end
