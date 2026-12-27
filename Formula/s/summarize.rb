class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.31.2.tgz"
  sha256 "4a1860e32bce684821c884a9c8af2346e93fb8b5833aaec014df7ab39e2561ce"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "7407969e873ea2ed2a7d4fbd0ff03dc3a5de19ad211cf2bfbee0843a88972e96"
    sha256 cellar: :any_skip_relocation, all: "da747dc37f35a717996218fe7368d77c854e7e7d7ec795302ffe3880334781a0"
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
