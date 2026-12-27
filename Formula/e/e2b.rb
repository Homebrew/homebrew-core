class E2b < Formula
  desc "CLI to manage E2B sandboxes and templates"
  homepage "https://e2b.dev"
  url "https://registry.npmjs.org/@e2b/cli/-/cli-2.26.2.tgz"
  sha256 "7602f1c84f675ddbd211d601865054f04f5afefb670416068b91bcf008712a76"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4957960bdaa84bfc81d151225eedf103c34dd14169fbf4b91922ff9c8c9862da"
    sha256 cellar: :any_skip_relocation, all: "a5733458c5b40c1e5acfc046351987899fa4afaf4b859242f8c96acc7447f240"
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
