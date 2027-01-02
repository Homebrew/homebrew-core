class Libspiro < Formula
  desc "Library to simplify the drawing of curves"
  homepage "https://github.com/fontforge/libspiro"
  url "https://github.com/fontforge/libspiro/releases/download/20261231/libspiro-dist-20261231.tar.gz"
  sha256 "6e365b1e4114cd97ee476fccd99a0221c7ab17822d557aeb4331e2ee8f056fa0"
  license "GPL-3.0-or-later"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/fontforge/libspiro.git", branch: "master"

  bottle do
    manifest_sha256 "d12e35be8910856746f80760d42d92d53bd1458d74d3e1466e143a6bc7cb033d"
    sha256 cellar: :any, arm64_golden_gate: "b17cee05417bc1a7e64293f019c78953c034bbb902091ca9d7255ed946b90c66"
    sha256 cellar: :any, arm64_tahoe:       "f4437fa684d9057c491dcea64b14651f00dcbd1974477829a79690e5f63bb9f3"
    sha256 cellar: :any, arm64_sequoia:     "c611482a46b00616ff1af6bb31a1a5d0ee783b211cbbca5e8c229fd3fb40a710"
    sha256 cellar: :any, arm64_linux:       "c65b032e7c8ff3dbf9483f07576c909430538dd40f33d0f88a91e9d4f7bb6196"
    sha256 cellar: :any, x86_64_linux:      "c434374538178e7cf088c952ae2707b3770637406ec01702e88255b945da1de4"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  # Fix inverted check using `sincos()` by default, which is missing on macOS 15
  patch do
    url "https://github.com/fontforge/libspiro/commit/a88a742e3f569c4e081635ada616e3ac4cba5333.patch?full_index=1"
    sha256 "85dd5aa254eb7d4bdb2a3629ef60dbb6a3183bc4203781c401bd67f0aa0c6786"
    type :unofficial
    resolves "https://github.com/fontforge/libspiro/pull/34"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <spiroentrypoints.h>
      #include <bezctx.h>

      void moveto(bezctx *bc, double x, double y, int open) {}
      void lineto(bezctx *bc, double x, double y) {}
      void quadto(bezctx *bc, double x1, double y1, double x2, double y2) {}
      void curveto(bezctx *bc, double x1, double y1, double x2, double y2, double x3, double t3) {}
      void markknot(bezctx *bc, int knot) {}

      int main() {
        int done;
        bezctx bc = {moveto, lineto, quadto, curveto, markknot};
        spiro_cp path[] = {
          {-100, 0, SPIRO_G4}, {0, 100, SPIRO_G4},
          {100, 0, SPIRO_G4}, {0, -100, SPIRO_G4}
        };

        SpiroCPsToBezier1(path, sizeof(path)/sizeof(spiro_cp), 1, &bc, &done);
        return done == 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lspiro", "-o", "test"
    system "./test"
  end
end
