class Lazycut < Formula
  desc "Terminal-based video trimming TUI"
  homepage "https://github.com/ozemin/lazycut"
  url "https://github.com/ozemin/lazycut/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "e5c3c408c8a4730f856715a047e60227c2672a63e5856d05499b46d787f05a48"
  license "MIT"

  bottle do
    manifest_sha256 "45becb64dd892d2c78dda27e17f6e803ec212cc884a615b4b67127d99006fdae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6e9fc469f2f867a4e6111b5424fba2afcdd69df22f71288e283e16b0e7d5e299"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "467c573425af5e32aba61c7fcc9b418acdacb4f71c06db805936041e95347700"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1719f957188cd6843e3a19fed2908438b8204485d799ec5a118d6df9e364869"
  end

  depends_on "go" => :build
  depends_on "chafa"
  depends_on "ffmpeg"
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lazycut --version")

    system "ffmpeg", "-f", "lavfi", "-i", "testsrc2=duration=3:size=320x240:rate=25",
           "-c:v", "libx264", "-t", "3", testpath/"test.mp4"
    output = shell_output("#{bin}/lazycut probe #{testpath}/test.mp4")
    assert_match "Duration:", output
    assert_match "Resolution:", output

    system bin/"lazycut", "trim", "--in", "00:00:00", "--out", "00:00:02",
           "-o", testpath/"trimmed.mp4", testpath/"test.mp4"
    assert_path_exists testpath/"trimmed.mp4"
  end
end
