class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.29.2.tgz"
  sha256 "b2a58aaaf64019732aad092b9beffc04f44bf89fbc833dd709b0f10ffff52d9b"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "f85afcf0a9e5e11bb8462870f7ae382e21f2da1384b43a66084004ee47fd2c95"
    sha256 cellar: :any_skip_relocation, all: "816ae69a2848a2bfc67f9673503fc7140118119252d17acf2c97d05de5e3849e"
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
