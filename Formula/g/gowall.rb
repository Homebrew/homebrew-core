class Gowall < Formula
  desc "Tool to convert a Wallpaper's color scheme / palette"
  homepage "https://achno.github.io/gowall-docs/"
  url "https://github.com/Achno/gowall/archive/refs/tags/v0.2.5.tar.gz"
  sha256 "2533b40a24153bf6ef13f3f396968145ec1377dd826b9febe219af6787926b7f"
  license "MIT"
  head "https://github.com/Achno/gowall.git", branch: "main"

  bottle do
    manifest_sha256 "94bf708942dc9bcf753c560e4c67dadd3b28658db40af1ede7179088518fe021"
    sha256 cellar: :any, arm64_golden_gate: "d62ce1ce434513fcdb90556fde75fc57bf093ed93cbb07f0095a821360d751e6"
    sha256 cellar: :any, arm64_tahoe:       "82823920cdb9f052ec3bfa47daaa0e5c455adb0d928be9f03feb35c29447e588"
    sha256 cellar: :any, arm64_sequoia:     "ae07c0e18bcd75d3f902316a8fcbe85725e9518129e2c72625a6d31befd3ad9d"
    sha256 cellar: :any, arm64_linux:       "c9b76ae5877de02569ddaa91125715c469a2444ce37ce886ad1a5c7153bc36ae"
    sha256 cellar: :any, x86_64_linux:      "b7e252873d3cd68429425c6eb66ed5bf968d697ae2891b84e8789cc088c9c99c"
  end

  depends_on "go" => :build
  depends_on "mupdf"

  resource "go-fitz" do
    url "https://github.com/gen2brain/go-fitz/archive/refs/tags/v1.24.15.tar.gz"
    sha256 "086b656bbb00c314083b7097b1d295f98034f4d75ffddf4fc706a5f1c3c5cf6b"

    livecheck do
      url "https://raw.githubusercontent.com/Achno/gowall/refs/tags/v#{LATEST_VERSION}/go.mod"
      regex(%r{github\.com/gen2brain/go-fitz\s+v?(\d+(?:\.\d+)+)}i)
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download", "all"
  end

  def install
    # Work around https://github.com/gen2brain/go-fitz/issues/143
    (buildpath/"go-fitz").install resource("go-fitz")
    go_version = Formula["go"].version.major_minor
    (buildpath/"go.work").write <<~GOMOD
      go #{go_version}
      use .
      replace github.com/gen2brain/go-fitz => ./go-fitz
    GOMOD
    inreplace "go-fitz/fitz_cgo.go", "C.int(len(buf))", "C.size_t(len(buf))"

    ENV["CGO_ENABLED"] = "1" # for go-fitz
    # Workaround to avoid patchelf corruption when cgo is required
    if OS.linux? && Hardware::CPU.arm64?
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    system "go", "build", *std_go_args(tags: "extlib")

    generate_completions_from_executable(bin/"gowall", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gowall --version")

    assert_match "arcdark", shell_output("#{bin}/gowall list")

    system bin/"gowall", "extract", test_fixtures("test.jpg")
  end
end
