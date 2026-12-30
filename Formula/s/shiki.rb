class Shiki < Formula
  desc "Beautiful yet powerful syntax highlighter"
  homepage "https://shiki.style/"
  url "https://registry.npmjs.org/@shikijs/cli/-/cli-4.8.3.tgz"
  sha256 "084d5e993d0fbf1a5d89b46f75f30de0355dc6a41ddd73e6555c8217235fc0e8"
  license "MIT"

  bottle do
    manifest_sha256 "9a2aaf0a24fd7a93ffc17c4467c2c97165c7b6f4898572d2d7bb1d1b805e8eaa"
    sha256 cellar: :any_skip_relocation, all: "a7b87f8a1f45d59649dea9a96cd1aa227c2ad034d2354ce0f9f7a8a2dda45898"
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
