class Jbig2enc < Formula
  desc "JBIG2 encoder (for monochrome documents)"
  homepage "https://github.com/agl/jbig2enc"
  url "https://github.com/agl/jbig2enc/archive/refs/tags/0.33.tar.gz"
  sha256 "89a2b5589a13ac3360a9d2c8dd4062597d36de811930cfce6fba2344ebfc12db"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/agl/jbig2enc.git", branch: "master"

  bottle do
    manifest_sha256 "e61809d93604eb807e716f87201082cd32329ead2cc792fb8f14a88cab53475a"
    sha256 cellar: :any, arm64_golden_gate: "4cecb88e5d6fd7fa6e0a092013073815426dd8038656f15f12be07d4d8e1e861"
    sha256 cellar: :any, arm64_tahoe:       "18b97c2d66516fccffcd042070da3eed62aecbe279e687de295ba11df226baca"
    sha256 cellar: :any, arm64_sequoia:     "eb58eb094fba8ca1895dbbc6ed6e31f9d032ae4dedb7960da65f7a2150754b6f"
    sha256 cellar: :any, arm64_linux:       "fdfde867d644cb127350104f77619cd4e6134ca18902a5ba1e515579450d5b45"
    sha256 cellar: :any, x86_64_linux:      "89a9fa39e6551cbfff5f9280348d05a913e71c5d14f9fbc14f4596dea28a9700"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "leptonica"

  on_macos do
    depends_on "giflib"
    depends_on "jpeg-turbo"
    depends_on "libpng"
    depends_on "libtiff"
    depends_on "webp"
  end

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{bin}/jbig2 -s -S -p -v -O out.png #{test_fixtures("test.jpg")} 2>&1")
    assert_match "no graphics found in input image", output
    assert_path_exists testpath/"out.png"
  end
end
