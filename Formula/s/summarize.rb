class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.29.0.tgz"
  sha256 "d57a6b394e92eed1223afee619c343ac51428c0630d0d9d0675c1b117ea7c3ad"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "00bd214d8d71fcc00d5499e4962fb5ba83141044d362097ed6bf59e34df2d379"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0acd0c0a6f62c52ba535112ebdd8c0664ff005f297217c9987c0222a60e42c71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0acd0c0a6f62c52ba535112ebdd8c0664ff005f297217c9987c0222a60e42c71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0acd0c0a6f62c52ba535112ebdd8c0664ff005f297217c9987c0222a60e42c71"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a1c11fb4ddc6b65e562838bb6a85a8a3ba573289f3e4a6becc8ff4e96b4b28f9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a1c11fb4ddc6b65e562838bb6a85a8a3ba573289f3e4a6becc8ff4e96b4b28f9"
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
