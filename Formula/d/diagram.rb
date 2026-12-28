class Diagram < Formula
  desc "CLI app to convert ASCII arts into hand drawn diagrams"
  homepage "https://github.com/esimov/diagram"
  url "https://github.com/esimov/diagram/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "f88bc99975ade753435ecf0e7a6470611f77563eb73b94d56fa6b6bafb4b8561"
  license "MIT"
  head "https://github.com/esimov/diagram.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "a462a2a39ffc7cd73053a808b8ba11ba58826d820e1e2079966a13fac65b9383"
    sha256 arm64_golden_gate: "bedb3bee7ec922d05f9789648fd17c21a1b943b47a2aad52bb4bf63ade778d12"
    sha256 arm64_tahoe:       "18d212e827d8ce44a2de2ede7cd8ba9cce2c1815c6e8fe8f899a633c366b7a03"
    sha256 arm64_sequoia:     "2ec31820af051c50cd7544f640325e9e5cb89c96cbd56ffdbf9ee247c74581b9"
    sha256 arm64_linux:       "ffea4c190ba897292271e822819643593713418d0edf1d7ceb87055abf9d19da"
    sha256 x86_64_linux:      "79485d0609c3ccff580fb81ab49f87e730dd8f6db3cbdf8913b69e6d5b7c9bf1"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "vulkan-headers" => :build
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "libxcursor"
    depends_on "libxfixes"
    depends_on "libxkbcommon"
    depends_on "wayland"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required (for gioui.org/internal/vk)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    system "go", "build", *std_go_args(ldflags: "-X main.defaultFontFile=#{pkgshare}/gloriahallelujah.ttf")

    pkgshare.install ["sample.txt", "font/gloriahallelujah.ttf"]
  end

  test do
    cp pkgshare/"sample.txt", testpath
    with_test_process(bin/"diagram", "-in", "sample.txt", "-out", testpath/"output.png") do
      sleep 1
      assert_path_exists testpath/"output.png"
    end
  end
end
