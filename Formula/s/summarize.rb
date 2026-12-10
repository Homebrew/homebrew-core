class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.29.0.tgz"
  sha256 "d57a6b394e92eed1223afee619c343ac51428c0630d0d9d0675c1b117ea7c3ad"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "e870e4450fab14029666a194ac615ef351710f033581b8625727de0e67f783ac"
    sha256 cellar: :any_skip_relocation, all: "19c8630ca2cc219ef3a6772a3cbd77ebd39e9f527ef8049869672c3edf43397e"
  end

  depends_on "ffmpeg"
  depends_on "node"
  depends_on "tesseract"
  depends_on "yt-dlp"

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
