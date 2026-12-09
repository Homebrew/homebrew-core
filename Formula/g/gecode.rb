class Gecode < Formula
  desc "Toolkit for developing constraint-based systems and applications"
  homepage "https://www.gecode.dev/"
  url "https://github.com/Gecode/gecode/archive/refs/tags/release-6.6.2.tar.gz"
  sha256 "cd8ccbedbdfae964c9b61a8093409ac3746d300f782caaf9250b4161d8aa59d5"
  license "MIT"
  compatibility_version 5

  bottle do
    manifest_sha256 "925f90113f39604b7349e3abf54665b5bef084dc7d818567f286fb6ae7bb3681"
    sha256 cellar: :any, arm64_golden_gate: "63d0b433aa608fdc101dfe3da1eeebcbf42f1ffc61d0535b949c8205d6ec6643"
    sha256 cellar: :any, arm64_tahoe:       "461c353b1c9f9d0068a3f339acde80e44b18ef06c1a606f86fa239ef5bd02dea"
    sha256 cellar: :any, arm64_sequoia:     "653a114056c652a6cf21de2bfc2776940132d2e90d023fefd155efee3902e050"
    sha256 cellar: :any, arm64_linux:       "8eb61873b997d1552fefa2f49aafa70275ce5d6b8a8b0794cb14da96999ace78"
    sha256 cellar: :any, x86_64_linux:      "49eaec3410dce06998fce9c93098a48c32d024827df09a4e66c7580f837af16e"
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
