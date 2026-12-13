class Libspiro < Formula
  desc "Library to simplify the drawing of curves"
  homepage "https://github.com/fontforge/libspiro"
  url "https://github.com/fontforge/libspiro/releases/download/20261208/libspiro-dist-20261208.tar.gz"
  sha256 "26173531494e2da8661f59fde227449bbe447c1b5f88f78b416643be185d100b"
  license "GPL-3.0-or-later"
  version_scheme 1
  compatibility_version 1

  bottle do
    manifest_sha256 "a3a250f8a912c1e652434f4c4aee96bbd6a08f0bf8fa019e1170595bcd5f195a"
    sha256 cellar: :any, arm64_golden_gate: "41c783e42e734683e2cea915948b21c2ea709337b9ee50a74483995fd1af2b5e"
    sha256 cellar: :any, arm64_tahoe:       "385cd095ca848cd3ee2eed331da91a284ea09e1b9beb8662a0a4fb3c05779e3b"
    sha256 cellar: :any, arm64_sequoia:     "079e3568e855bcc6bd2f145ad5f172f458c9fc9eb86777a2b493ff512e3880bc"
    sha256 cellar: :any, arm64_linux:       "61131e98a444a0adb43de3e1d7ddfed26c75f3145e4888ebffe57fe305a559c7"
    sha256 cellar: :any, x86_64_linux:      "2c91bc8a92f9297ef4342454eac99398d3661b2bd25b7d7922c98c9b08a3df6c"
  end

  head do
    url "https://github.com/fontforge/libspiro.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  deny_network_access!

  def install
    if build.head?
      system "autoreconf", "--force", "--install", "--verbose"
      system "automake"
    end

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
