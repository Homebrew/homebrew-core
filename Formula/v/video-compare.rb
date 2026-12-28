class VideoCompare < Formula
  desc "Split screen video comparison tool using FFmpeg and SDL2"
  homepage "https://github.com/pixop/video-compare"
  url "https://github.com/pixop/video-compare/archive/refs/tags/20261224.tar.gz"
  sha256 "106e94cd92d75a5c205914a7a0004eeca733a4909902738867b322ee8041a4b8"
  license "GPL-2.0-only"

  bottle do
    manifest_sha256 "8a1518cd7ed9cca3c9c33b3a5a8eb4feeca0f9cc47d83d9a90ccefed0e932ef8"
    sha256 cellar: :any, arm64_golden_gate: "3d28d369328a308cc44b7660532cc3217ece1de199243f2094b905caaac1338c"
    sha256 cellar: :any, arm64_tahoe:       "018c05d904f912e0fbedd5ef86ec9cbc387daaab4d0d90d47b58d35966b5a042"
    sha256 cellar: :any, arm64_sequoia:     "1bfcdefcadfcd2e5239434b8a17c7ca5a80a859ffa9200b05eda37fc2558eff0"
    sha256 cellar: :any, arm64_linux:       "7a3982fcb1696f63dd3053bf742a77ae52475406e9d0931097f02479f4f2e652"
    sha256 cellar: :any, x86_64_linux:      "ebad1c14b347c42f69d3f2da3c6bd5ddbc5916c0cd48fb7af0eb3e50e57c1503"
  end

  depends_on "ffmpeg"
  depends_on "sdl2-compat"
  depends_on "sdl2_ttf"

  deny_network_access!

  def install
    system "make"
    bin.install "video-compare"
  end

  test do
    testvideo = test_fixtures("test.gif") # GIF is valid ffmpeg input format
    with_test_process(bin/"video-compare", testvideo, testvideo) do
      sleep 3
    end
  end
end
