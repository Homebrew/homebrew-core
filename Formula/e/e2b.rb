class E2b < Formula
  desc "CLI to manage E2B sandboxes and templates"
  homepage "https://e2b.dev"
  url "https://registry.npmjs.org/@e2b/cli/-/cli-2.26.2.tgz"
  sha256 "7602f1c84f675ddbd211d601865054f04f5afefb670416068b91bcf008712a76"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "521b3bab24e75e8bdfbc7b165dbb9e900355dfcc7d501e7f621117d1fa8a7b92"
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
