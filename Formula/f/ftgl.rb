class Ftgl < Formula
  desc "Freetype / OpenGL bridge"
  homepage "https://sourceforge.net/projects/ftgl/"
  url "https://downloads.sourceforge.net/project/ftgl/FTGL%20Source/2.1.3~rc5/ftgl-2.1.3-rc5.tar.gz"
  sha256 "5458d62122454869572d39f8aa85745fc05d5518001bcefa63bd6cbb8d26565b"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/ftgl[._-]v?(\d+(?:\.\d+)+(?:-rc\d*)?)\.t}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    rebuild 1
    manifest_sha256 "9c547b802f7438a9766380a33e844521caef208a6f23e5c6482c44d4a5382c1a"
    sha256 cellar: :any, arm64_golden_gate: "f677b9437ab41bb1ad94c2cd5484d92da50f0212c9424e0e42df41b055ea0d32"
    sha256 cellar: :any, arm64_tahoe:       "d86b7dc8f017e60eed95112754eece4328a2c730882af0766067ff44c6349297"
    sha256 cellar: :any, arm64_sequoia:     "98a9bf71426065b20a542ef792911d0ca66720085c62391af965cc85b1868fd6"
    sha256 cellar: :any, arm64_linux:       "e7e9d42686f24918f4295ac8de0d2616fd4122efe0ca85685369006f849de65b"
    sha256 cellar: :any, x86_64_linux:      "71e89de1d5c4c48a48da57c4b6578587065d29990a3e30d2f020d57fbdfe4cdd"
  end

  depends_on "pkgconf" => :test
  depends_on "freetype"

  on_linux do
    depends_on "libglvnd"
    depends_on "mesa-glu"
  end

  # build patch to fix type mismatch
  patch :DATA

  deny_network_access!

  def install
    # If doxygen is installed, the docs may still fail to build.
    # So we disable building docs.
    inreplace "configure", "set dummy doxygen;", "set dummy no_doxygen;"

    # Skip building the example program by failing to find GLUT (MacPorts)
    # by setting --with-glut-inc and --with-glut-lib
    args = %w[
      --disable-freetypetest
      --with-glut-inc=/dev/null
      --with-glut-lib=/dev/null
    ]

    args << "--with-gl-inc=#{formula_opt_include("mesa-glu")}" if OS.linux?
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args

    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <FTGL/ftgl.h>
      #include <stdio.h>

      int main() {
        FTGLfont *font = ftglCreatePixmapFont(NULL);

        ftglSetFontFaceSize(font, 72, 72);

        ftglDestroyFont(font);
        printf("Font object created and destroyed successfully.\\n");

        return 0;
      }
    C

    pkgconf_flags = shell_output("pkgconf --cflags --libs ftgl").chomp.split
    system ENV.cc, "test.c", "-o", "test", *pkgconf_flags
    system "./test"
  end
end

__END__
diff --git a/src/FTVectoriser.cpp b/src/FTVectoriser.cpp
index ea5c571..e0c4e2d 100644
--- a/src/FTVectoriser.cpp
+++ b/src/FTVectoriser.cpp
@@ -166,7 +166,7 @@ void FTVectoriser::ProcessContours()
     for(int i = 0; i < ftContourCount; ++i)
     {
         FT_Vector* pointList = &outline.points[startIndex];
-        char* tagList = &outline.tags[startIndex];
+        char* tagList = reinterpret_cast<char*>(&outline.tags[startIndex]);

         endIndex = outline.contours[i];
         contourLength =  (endIndex - startIndex) + 1;
