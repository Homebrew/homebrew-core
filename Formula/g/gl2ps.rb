class Gl2ps < Formula
  desc "OpenGL to PostScript printing library"
  homepage "https://www.geuz.org/gl2ps/"
  url "https://geuz.org/gl2ps/src/gl2ps-1.4.3.tgz"
  sha256 "2e0a5368917cf0e5467ba8618bc576f50ae9f316c61201635b09711c7908efcc"
  license "GL2PS"
  compatibility_version 1

  livecheck do
    url "https://geuz.org/gl2ps/src/"
    regex(/href=.*?gl2ps[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "e79de75d6ed92fe089f4fed2d6c13c52d18ab1eb13d300a3eafeb9a4d0d01b56"
    sha256 cellar: :any, arm64_golden_gate: "306d8d138cb40adc950ce752d265519bacf7b185ae46002bc0908037cf16eda5"
    sha256 cellar: :any, arm64_tahoe:       "724337e712867931d6b050ce100d90303e572a4336fef1bae8b60e98bdc85325"
    sha256 cellar: :any, arm64_sequoia:     "19e3f25148f2e0d5977e1c9df609c8eaeee7faa836f29f1805fb2c1f4c03648a"
    sha256 cellar: :any, arm64_linux:       "09d699744e7a05680ea92374b7ff7b4f2387c76fb848dcd132206d21e6f13cce"
    sha256 cellar: :any, x86_64_linux:      "b2dc2e633ba8ec7a6748dbc548b6e0e7350d0d052d49adc408d89b21eeaefb12"
  end

  depends_on "cmake" => :build
  depends_on "libpng"

  on_linux do
    depends_on "freeglut" => :test
    depends_on "xorg-server" => :test
    depends_on "libglvnd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    glu = OS.mac? ? "GLUT" : "GL"
    (testpath/"test.c").write <<~C
      #include <#{glu}/glut.h>
      #include <gl2ps.h>

      int main(int argc, char *argv[])
      {
        glutInit(&argc, argv);
        glutInitDisplayMode(GLUT_DEPTH);
        glutInitWindowSize(400, 400);
        glutInitWindowPosition(100, 100);
        glutCreateWindow(argv[0]);
        GLint viewport[4];
        glGetIntegerv(GL_VIEWPORT, viewport);
        FILE *fp = fopen("test.eps", "wb");
        GLint buffsize = 0, state = GL2PS_OVERFLOW;
        while( state == GL2PS_OVERFLOW ){
          buffsize += 1024*1024;
          gl2psBeginPage ( "Test", "Homebrew", viewport,
                           GL2PS_EPS, GL2PS_BSP_SORT, GL2PS_SILENT |
                           GL2PS_SIMPLE_LINE_OFFSET | GL2PS_NO_BLENDING |
                           GL2PS_OCCLUSION_CULL | GL2PS_BEST_ROOT,
                           GL_RGBA, 0, NULL, 0, 0, 0, buffsize,
                           fp, "test.eps" );
          gl2psText("Homebrew Test", "Courier", 12);
          state = gl2psEndPage();
        }
        fclose(fp);
        return 0;
      }
    C
    if OS.mac?
      system ENV.cc, "-L#{lib}", "-lgl2ps", "-framework", "OpenGL", "-framework", "GLUT",
                     "-framework", "Cocoa", "test.c", "-o", "test"
      # GLUT needs a WindowServer connection, which the test sandbox denies
      return
    end

    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lgl2ps", "-lglut", "-lGL"

    IO.pipe do |read_io, write_io|
      xvfb = formula_opt_bin("xorg-server")/"Xvfb"
      with_test_process(xvfb, "-displayfd", write_io.fileno.to_s, write_io => write_io) do
        write_io.close
        ENV["DISPLAY"] = ":#{read_io.read.strip}"
        system "./test"
      end
    end

    assert_path_exists testpath/"test.eps"
    assert_predicate File.size("test.eps"), :positive?
  end
end
