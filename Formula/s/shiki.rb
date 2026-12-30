class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.8.3.tgz"
  sha256 "084d5e993d0fbf1a5d89b46f75f30de0355dc6a41ddd73e6555c8217235fc0e8"
  license "MIT"

  bottle do
    manifest_sha256 "9f42ef0657ecc6d2d796146d2143526ec2e0f8a942ec932cf70e92089b0ebefd"
    sha256 cellar: :any_skip_relocation, all: "efcc818a7238a9d1195cdfa1eaf3dcb85b9bde25e4082bd6a155ad8b515eeef5"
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
