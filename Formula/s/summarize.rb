class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.27.0.tgz"
  sha256 "f32409f771c1c4cb3e741bd851c9925f7338935bac03f059a3fcbb0af21755d5"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "a62da61289932a99236f1513f8787f6fe1508af23ed0f7dd33fe9e1dbc9d1799"
    sha256 cellar: :any_skip_relocation, all: "edb6a87e9133aa4b6a51103a7db21117e9ddca825f7ce6cb72915297e2c7e945"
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
