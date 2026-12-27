class Summarize < Formula
  desc "Multi-modal AI tool to extract and summarize content"
  homepage "https://summarize.sh"
  url "https://registry.npmjs.org/@steipete/summarize/-/summarize-0.31.1.tgz"
  sha256 "502efc607ef86047ca1e238f76fab47a08d18c2c91729552c67d055812433f0e"
  license "MIT"
  head "https://github.com/steipete/summarize.git", branch: "main"

  bottle do
    manifest_sha256 "3adc783e83d16b2d761953024e652705360b11101243a90d6b6f1b0bd2798aa8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbd979cec8c639caf9872cb6f380e853b6e20d96f922b6d682a3184465a9d16e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbd979cec8c639caf9872cb6f380e853b6e20d96f922b6d682a3184465a9d16e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbd979cec8c639caf9872cb6f380e853b6e20d96f922b6d682a3184465a9d16e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "31bf34a6d2ac5edc4c54b4ecdde40b2b96f0d38a62e56a445239c1f8cd29bcf3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "31bf34a6d2ac5edc4c54b4ecdde40b2b96f0d38a62e56a445239c1f8cd29bcf3"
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
