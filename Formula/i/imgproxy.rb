class Imgproxy < Formula
  desc "Fast and secure server for resizing and converting remote images"
  homepage "https://imgproxy.net"
  url "https://github.com/imgproxy/imgproxy/archive/refs/tags/v4.0.27.tar.gz"
  sha256 "005f89f1dabec112c9ab4e9789fc51dc8f2d3e77525b695f6462cdc16ae64c72"
  license "Apache-2.0"
  head "https://github.com/imgproxy/imgproxy.git", branch: "master"

  bottle do
    manifest_sha256 "d5aded637b5673decd800ac0648b5bcc90076e267628b57075c656aca1ea5c3b"
    sha256 cellar: :any, arm64_golden_gate: "c7fe9d0852429847b76e43ae2fd38e2c80a1ce325f4e9e7da2003f0e29e50330"
    sha256 cellar: :any, arm64_tahoe:       "b79450330804321c63a725e2129b6149198edbba7938b1cc5032013d9bf2f73f"
    sha256 cellar: :any, arm64_sequoia:     "0cdeaf4bc194eda7141f397f8f7183646fd7a1218c5ec8462506770052e4e9ff"
    sha256 cellar: :any, arm64_linux:       "96c748dcd741c734ecc84fc9a6f942297fd6385425d3d7e23896bcf91073cd08"
    sha256 cellar: :any, x86_64_linux:      "3a667f333a8ed4f6d7f96bb51535bd1b6fd8fef616c8812669fca7714705d3fc"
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
