class Gecode < Formula
  desc "Toolkit for developing constraint-based systems and applications"
  homepage "https://www.gecode.dev/"
  url "https://github.com/Gecode/gecode/archive/refs/tags/release-6.6.3.tar.gz"
  sha256 "41a6ef8a258c6c638d9aad45e18a87b4dad7492dc89318e68edbd40747aadb16"
  license "MIT"
  compatibility_version 6

  bottle do
    manifest_sha256 "be32941cace852638ae9f0436a4f0bef6cca61170ac8bd0328b659f5f467ca11"
    sha256 cellar: :any, arm64_golden_gate: "318027f302425ef5803614f65b67627f47494bd7a8f252a6a0a64512d90525d2"
    sha256 cellar: :any, arm64_tahoe:       "24095b491705ede3e0ee741109d4e57dc4c53d8d89a4d5b7642798d2498709f0"
    sha256 cellar: :any, arm64_sequoia:     "936615177e5c6bc3c3a37010e60b35cc28bb8d4a357ac16e60eff9bfff0fb448"
    sha256 cellar: :any, arm64_linux:       "b77adeac61254ed086b085d86a692ba7c92dc6fd05d9faf31f403fa636cf7fcd"
    sha256 cellar: :any, x86_64_linux:      "8bfb1edd8cd1ee730d74b1a3eb958b0238a594a88e8b68b84da861968619457e"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "qtbase"

  deny_network_access!

  def install
    args = %w[
      -DGECODE_ENABLE_EXAMPLES=OFF
      -DGECODE_ENABLE_GIST=ON
      -DGECODE_ENABLE_MPFR=OFF
      -DGECODE_ENABLE_QT=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <gecode/driver.hh>
      #include <gecode/int.hh>
      #include <QtWidgets/QtWidgets>
      using namespace Gecode;
      class Test : public Script {
      public:
        IntVarArray v;
        Test(const Options& o) : Script(o) {
          v = IntVarArray(*this, 10, 0, 10);
          distinct(*this, v);
          branch(*this, v, INT_VAR_NONE(), INT_VAL_MIN());
        }
        Test(Test& s) : Script(s) {
          v.update(*this, s.v);
        }
        virtual Space* copy() {
          return new Test(*this);
        }
        virtual void print(std::ostream& os) const {
          os << v << std::endl;
        }
      };
      int main(int argc, char* argv[]) {
        Options opt("Test");
        opt.iterations(500);
        Gist::Print<Test> p("Print solution");
        opt.inspect.click(&p);
        opt.parse(argc, argv);
        Script::run<Test, DFS, Options>(opt);
        return 0;
      }
    CPP

    flags = %W[
      -I#{include}
      -L#{lib}
      -lgecodedriver
      -lgecodesearch
      -lgecodeint
      -lgecodekernel
      -lgecodesupport
      -lgecodegist
    ]
    flags += shell_output("pkgconf --cflags --libs Qt6Widgets").chomp.split

    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test", *flags
    assert_match "{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}", shell_output("./test")
  end
end
