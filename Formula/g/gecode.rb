class Gecode < Formula
  desc "Toolkit for developing constraint-based systems and applications"
  homepage "https://www.gecode.dev/"
  url "https://github.com/Gecode/gecode/archive/refs/tags/release-6.6.1.tar.gz"
  sha256 "9bdfb27e5c23a8784fb04c9165e5ab768889bdf1f91624da51a932bba9f41bfe"
  license "MIT"
  compatibility_version 4

  bottle do
    manifest_sha256 "bbc4fc2cadcceef121222aa93f6e56344929359a19c6455f7d71e9c998dfd957"
    sha256 cellar: :any, arm64_golden_gate: "2cbfe428a6b8aac356c7579ebbf6c636431e7f1fcdc5b9eeec4a8691ef21e130"
    sha256 cellar: :any, arm64_tahoe:       "913fbf36bb33f1309b90b621d1df044ebf353e9a632ca4972cd56dca2e6f187b"
    sha256 cellar: :any, arm64_sequoia:     "86fcb0e177da6487dd584a9fd06438af26e4ce3838f5f956c32ecff77e13bb6f"
    sha256 cellar: :any, arm64_linux:       "57367d152a603c6796fca4ebeb0f734cc993c82744b5d300e147fd9674ad4d12"
    sha256 cellar: :any, x86_64_linux:      "a4ec16eddf97927e8f8c43d51094488624e498fffee36290febf6cd8bfd7cc9f"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "qtbase"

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
