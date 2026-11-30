class Imgproxy < Formula
  desc "Fast and secure server for resizing and converting remote images"
  homepage "https://imgproxy.net"
  url "https://github.com/imgproxy/imgproxy/archive/refs/tags/v4.0.26.tar.gz"
  sha256 "3775fdd5ecf41bd69b2acea6ce9eeecfca41ccb85318f091ee475a71be8310cd"
  license "Apache-2.0"
  head "https://github.com/imgproxy/imgproxy.git", branch: "master"

  bottle do
    manifest_sha256 "a1c334869f52ea9f12971e6e4d81e2ea8bfab18c337d5f61f0cc523e81eaa691"
    sha256 cellar: :any, arm64_golden_gate: "7ed052857fac24dda83a358bd9a1080b5947d7dc0c45ebf0b50db42cb7341197"
    sha256 cellar: :any, arm64_tahoe:       "977f3ef8ee6bcba57b78ef7902c129a2af4871f41b6ba3a3f097a30e253b28ed"
    sha256 cellar: :any, arm64_sequoia:     "eb89ad3b8688b580c5d9a882d239c132efe91f13f50bc0493b878a23c3b82e36"
    sha256 cellar: :any, arm64_linux:       "b61df6be3cbef0e01ba521b4c343515acfe06275189ebb74cbed8400c4777b60"
    sha256 cellar: :any, x86_64_linux:      "f4c8bb8b97c4fb3e1b6ff11028712fd974b2366b1a7d0df4d242ab22e1419e0b"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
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
