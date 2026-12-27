class Glew < Formula
  desc "OpenGL Extension Wrangler Library"
  homepage "https://glew.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/glew/glew/2.3.1/glew-2.3.1.tgz"
  sha256 "b64790f94b926acd7e8f84c5d6000a86cb43967bd1e688b03089079799c9e889"
  license "BSD-3-Clause"
  revision 1
  compatibility_version 1
  head "https://github.com/nigels-com/glew.git", branch: "master"

  bottle do
    manifest_sha256 "64fb8ea7093822bbcb6e20fa3e3a633a7a68ef780a4ec82a08a0597294e8a434"
    sha256 cellar: :any, arm64_golden_gate: "d767b5b74ffa7f053719c67e8cc972cc81f8158c3a745f4c7abf2cff0137545e"
    sha256 cellar: :any, arm64_tahoe:       "03afa3b05ad207cdde6d7396348017f51b83c793b2fbc85155a6f22b954a351f"
    sha256 cellar: :any, arm64_sequoia:     "5eaf201eb45f9220d604374a9f235f462463fc26e6a9a09b0e51ed00f14d2c84"
    sha256 cellar: :any, arm64_linux:       "b87ee6dff6834fa17d056a0c9474c4e6cc55cb9cb50cbf6842ed369981c56109"
    sha256 cellar: :any, x86_64_linux:      "ecaf45fc5497118be669b2b6805e062d8f198965c8b92eb1815158a6a33d2f9a"
  end

  depends_on "cmake" => [:build, :test]

  on_linux do
    depends_on "freeglut" => :test
    depends_on "xorg-server" => :test
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "mesa-glu"
  end

  deny_network_access!

  def install
    system "cmake", "-S", "build/cmake", "-B", "_build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args(find_framework: "FIRST")
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
    doc.install Dir["doc/*"]
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test_glew)

      set(CMAKE_CXX_STANDARD 11)

      find_package(OpenGL REQUIRED)
      find_package(GLEW REQUIRED)

      add_executable(${PROJECT_NAME} main.cpp)
      target_link_libraries(${PROJECT_NAME} PUBLIC OpenGL::GL GLEW::GLEW)
    CMAKE

    (testpath/"main.cpp").write <<~CPP
      #include <GL/glew.h>

      int main()
      {
        return 0;
      }
    CPP

    system "cmake", "-S", ".", "-B", "build", "-Wno-author"
    system "cmake", "--build", "build"

    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <GL/glew.h>
      #ifdef __APPLE__
      #include <OpenGL/OpenGL.h>
      #else
      #include <GL/glut.h>
      #endif

      int main(int argc, char** argv) {
        #ifdef __APPLE__
        CGLPixelFormatAttribute attributes[] = {kCGLPFAAllowOfflineRenderers, 0};
        CGLPixelFormatObj format;
        CGLContextObj context;
        GLint count;
        assert(CGLChoosePixelFormat(attributes, &format, &count) == kCGLNoError);
        assert(format);
        assert(CGLCreateContext(format, NULL, &context) == kCGLNoError);
        CGLDestroyPixelFormat(format);
        assert(CGLSetCurrentContext(context) == kCGLNoError);
        #else
        glutInit(&argc, argv);
        glutCreateWindow("GLEW Test");
        #endif
        GLenum err = glewInit();
        if (GLEW_OK != err) {
          return 1;
        }
        #ifdef __APPLE__
        CGLSetCurrentContext(NULL);
        CGLDestroyContext(context);
        #endif
        return 0;
      }
    C
    flags = %W[-L#{lib} -lGLEW]
    if OS.mac?
      flags << "-framework" << "OpenGL"
    else
      flags << "-lglut"
    end
    system ENV.cc, testpath/"test.c", "-o", "test", *flags
    if OS.linux? && ENV.exclude?("DISPLAY")
      system formula_opt_bin("xorg-server")/"xvfb-run", "./test"
    else
      system "./test"
    end
  end
end
