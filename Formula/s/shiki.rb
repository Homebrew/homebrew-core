class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.6.1.tgz"
  sha256 "8dc59f6020c546efd412eb2f4935245386ec7b9547aa888a570dd1782caf31f5"
  license "MIT"

  bottle do
    manifest_sha256 "648788386971ddfae3732290e1941924b73a0ffc465c4f49951236097830100e"
    sha256 cellar: :any_skip_relocation, all: "68b900825f38b15c996226e1333b63d60bd0bcc874895b7f0c3e1d0e25343b01"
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
