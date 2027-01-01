class Simgrid < Formula
  include Language::Python::Shebang

  desc "Studies behavior of large-scale distributed systems"
  homepage "https://simgrid.org/"
  url "https://gitlab.inria.fr/simgrid/simgrid/-/archive/v4.1/simgrid-v4.1.tar.bz2"
  sha256 "a3d02f52cfb9c2e341c380cd8e3b43da4b4885161d8e96f4b033e0d3cc8af611"
  license "LGPL-2.1-only"
  revision 4

  livecheck do
    url :homepage
    regex(/href=.*?simgrid[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "d6f5473ccfb2fbde3fa3e8096b26a05872a88d6e859189bbd51ef71d67a7d617"
    sha256 arm64_golden_gate: "3206d4a5f221817ea71273b0ae6f24cb8860d147990d752bb5fee33f77f068a3"
    sha256 arm64_tahoe:       "e52eb3762043a8763cd5290ead5276a9be4cc2462ec175d9c046b1ea1f63124d"
    sha256 arm64_sequoia:     "f3a85ac88a5e945b98c7b431f4374ad7b7fcad431e764491b43ddfc1f6670c5b"
    sha256 arm64_linux:       "32af11874ee3f901900aef82d6938aa37c7195f8346473cf79a45fa44f32a151"
    sha256 x86_64_linux:      "d9ff94f5d0e57c75c68dff5a476c65c36f688f3b7a3fa97c43bf231035fc75e1"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "graphviz"

  uses_from_macos "python"

  deny_network_access!

  def install
    # Avoid superenv shim references
    inreplace "src/smpi/smpicc.in", "@CMAKE_C_COMPILER@", DevelopmentTools.locate(ENV.cc)
    inreplace "src/smpi/smpicxx.in", "@CMAKE_CXX_COMPILER@", DevelopmentTools.locate(ENV.cxx)

    # Work around build error: ld: library not found for -lcgraph
    ENV.append "LDFLAGS", "-L#{formula_opt_lib("graphviz")}"

    system "cmake", "-S", ".", "-B", "build",
                    "-DPython3_EXECUTABLE=#{which("python3")}",
                    "-Denable_debug=on",
                    "-Denable_compile_optimizations=off",
                    "-Denable_fortran=off",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    rewrite_shebang detected_python_shebang(use_python_from_path: true), *bin.children
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>
      #include <simgrid/engine.h>

      int main(int argc, char* argv[]) {
        printf("%f", simgrid_get_clock());
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lsimgrid",
                   "-o", "test"
    system "./test"
  end
end
