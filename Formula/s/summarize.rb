class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.30.0.tgz"
  sha256 "be0cf8c3d185fceadf72e058b1e2a4ba48444afc69482aa790bc9a8b56e05e33"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "c722f3897a684d5a0a5395239817ec8cbbd9f3326fd3479aed5640750984c2ed"
    sha256 cellar: :any_skip_relocation, all: "890ba6d92dee83ea4c682c4855f89452edfd5fcaea224fcbc7ded498618898cb"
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
