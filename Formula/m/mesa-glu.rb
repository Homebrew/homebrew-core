class MesaGlu < Formula
  desc "Mesa OpenGL Utility library"
  homepage "https://gitlab.freedesktop.org/mesa/glu"
  url "https://archive.mesa3d.org/glu/glu-9.0.3.tar.xz"
  sha256 "bd43fe12f374b1192eb15fe20e45ff456b9bc26ab57f0eee919f96ca0f8a330f"
  license all_of: ["SGI-B-1.1", "SGI-B-2.0"]
  revision 1
  compatibility_version 1
  head "https://gitlab.freedesktop.org/mesa/glu.git", branch: "master"

  bottle do
    manifest_sha256 "f62fe7de0be02ec9318da1b36d3f20313809752683bff4e9feeb9c1680b61704"
    sha256 cellar: :any, arm64_golden_gate: "f654953118729fe8de98f6ccb95d9063ed4412ef21aeeca20495df072cd67917"
    sha256 cellar: :any, arm64_tahoe:       "052e08fef8f7aa42efbd9afe8be9c22e17f7c957adfa649b27a41e35197b3c72"
    sha256 cellar: :any, arm64_sequoia:     "fa756eb6ab74e6d3717203ed2b92cc7152ff0f14ac89eae7ede4ef61385121ff"
    sha256 cellar: :any, arm64_linux:       "ec91be51683cfa776bd5a2377854ce4b8ecd746b45c30c7898955e1f8bcbcf0f"
    sha256 cellar: :any, x86_64_linux:      "53ac0656761281f6800046fb8e2d89243343a5fb6c9fff1f0fdf624f0e7333c8"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  on_macos do
    depends_on "mesa"
  end

  on_linux do
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    gl_provider = OS.linux? ? "glvnd" : "gl"
    system "meson", "setup", "build", "-Dgl_provider=#{gl_provider}", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <GL/glu.h>

      int main(int argc, char* argv[]) {
        static GLUtriangulatorObj *tobj;
        GLdouble vertex[3], dx, dy, len;
        int i = 0;
        int count = 5;
        tobj = gluNewTess();
        gluBeginPolygon(tobj);
        for (i = 0; i < count; i++) {
          vertex[0] = 1;
          vertex[1] = 2;
          vertex[2] = 0;
          gluTessVertex(tobj, vertex, 0);
        }
        gluEndPolygon(tobj);
        return 0;
      }
    CPP
    system ENV.cxx, "-I#{include}", "test.cpp", "-L#{lib}", "-lGLU"
  end
end
