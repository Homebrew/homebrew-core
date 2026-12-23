class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.8.2.tgz"
  sha256 "e44159b99e434e88f5c18c9bb370f4afdfbe6fe535544b40898da8b5cf6070bf"
  license "MIT"

  bottle do
    manifest_sha256 "26793b3be04521a69f5752de7e79bacc8f37e5f05b87ab4f902e98331f1367d2"
    sha256 cellar: :any_skip_relocation, all: "7d0113acb05d3cbb70763ed30fab5214af85e7dede7274df9b04f8dbf95ea530"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shiki --version")

    (testpath/"test.txt").write <<~TXT
      Hello, world!
    TXT

    assert_match "Hello, world!", shell_output("#{bin}/shiki #{testpath}/test.txt")
  end
end
