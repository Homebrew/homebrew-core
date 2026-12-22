class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.29.2.tgz"
  sha256 "b2a58aaaf64019732aad092b9beffc04f44bf89fbc833dd709b0f10ffff52d9b"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "c7b47d94649f39b53d7a3b49721cebb261d7ad330387c65e5296f213a9cb6cae"
    sha256 cellar: :any_skip_relocation, all: "3f41f207ededa426174a06ce39cf2b89940f11ac549f94439e3ca1902818d3c7"
  end

  depends_on "ffmpeg"
  depends_on "node"
  depends_on "tesseract"
  depends_on "yt-dlp"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/summarize --version")

    output = pipe_output("#{bin}/summarize - 2>&1", "Hello from Homebrew test.")
    assert_match "Hello from Homebrew test.", output
  end
end
