class Imgproxy < Formula
  desc "Fast and secure server for resizing and converting remote images"
  homepage "https://imgproxy.net"
  url "https://github.com/imgproxy/imgproxy/archive/refs/tags/v4.0.28.tar.gz"
  sha256 "b8c1347c5ed914b636957a6dd4073e43f097b4240d795e2dac30557de17eb2d9"
  license "Apache-2.0"
  head "https://github.com/imgproxy/imgproxy.git", branch: "master"

  bottle do
    manifest_sha256 "1914e8cb82902c1708bd45850273eb7baeb24b6aefb28f21789059e0154b7e90"
    sha256 cellar: :any, arm64_golden_gate: "f8b7d14e50243c58359494c22bf328981ff3028463c08bc5cbf80dabff7add4e"
    sha256 cellar: :any, arm64_tahoe:       "c79da01caa1eae46ab4cf79d2cd0039820611a9b11902c4f68b600b20156b8e0"
    sha256 cellar: :any, arm64_sequoia:     "3e09939162220e6b2a0db75b8212ffbe54cd63b76fb7848b05d7e4f7ee141891"
    sha256 cellar: :any, arm64_linux:       "8519b1caa4628d7751269ed3656f22cbf9636c50c99e143130f06e96eecabba6"
    sha256 cellar: :any, x86_64_linux:      "4743962972210408f4ab492d88b52aaf5df4d6aaebd8d030fad6a5e71c850004"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  # Remove vips 7 compatible code
  patch do
    url "https://github.com/imgproxy/imgproxy/commit/1a48f4f6cc6e5667f7963a12431a990b1e16b9e8.patch?full_index=1"
    sha256 "29b4e36d6e18c5105fcd5474cabf38967100bea3c47af327f5271406773dccab"
    type :unofficial
    resolves "https://github.com/imgproxy/imgproxy/pull/1755"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_LDFLAGS_ALLOW"] = "-s|-w"
    ENV["CGO_CFLAGS_ALLOW"] = "-Xpreprocessor"

    # Workaround to avoid patchelf corruption when cgo is required
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    system "go", "build", *std_go_args, "./cli"
  end

  test do
    port = free_port
    cp test_fixtures("test.jpg"), testpath/"test.jpg"

    ENV["IMGPROXY_BIND"] = "127.0.0.1:#{port}"
    ENV["IMGPROXY_LOCAL_FILESYSTEM_ROOT"] = testpath

    with_test_process(bin/"imgproxy") do
      sleep 20

      output = testpath/"test-converted.png"
      url = "http://127.0.0.1:#{port}/insecure/resize:fit:100:100:true/plain/local:///test.jpg@png"

      system "curl", "-s", "-o", output, url
      assert_path_exists output

      file_output = shell_output("file #{output}")
      assert_match "PNG image data", file_output
      assert_match "100 x 100", file_output
    end
  end
end
