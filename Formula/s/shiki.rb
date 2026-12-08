class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.6.1.tgz"
  sha256 "8dc59f6020c546efd412eb2f4935245386ec7b9547aa888a570dd1782caf31f5"
  license "MIT"

  bottle do
    manifest_sha256 "a61be618e764a298a0e0ce32566d551bbdf425692e75e76548354194acf8dbd7"
    sha256 cellar: :any_skip_relocation, all: "258c316e52046d32c465280c0ca41c6b37e2b73abb3d2cb43049a34526d8d642"
  end

  depends_on "node"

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
