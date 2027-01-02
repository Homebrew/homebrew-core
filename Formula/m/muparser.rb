class Muparser < Formula
  desc "C++ math expression parser library"
  homepage "https://github.com/beltoforion/muparser"
  url "https://github.com/beltoforion/muparser/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "efe2cbb20e7beb9ecb6c236ebe99277d2afed751fbb49d8785856a8e02bb3e25"
  license "BSD-2-Clause"
  compatibility_version 2
  head "https://github.com/beltoforion/muparser.git", branch: "main"

  bottle do
    manifest_sha256 "e3d498fc6e15db6875046a6c70c5379993c15ec4aecfcdbfe2c1e001df26e219"
    sha256 cellar: :any, arm64_golden_gate: "692a9585db3e7162f3477730f9ef9aa9ff21ed6d95f57b26cfc9d4a05f86d44e"
    sha256 cellar: :any, arm64_tahoe:       "d9c6d9d3bd407313e44c5a77e9829caa69a044d183c4ca59b58a4d86d122ed78"
    sha256 cellar: :any, arm64_sequoia:     "c8da222287360c402f139e11ee20305888cbb8c98f84ddb3d75ec256d8a64252"
    sha256 cellar: :any, arm64_linux:       "56f25f9cf87522c10e04dd28506fa49ecba42a83e6015bf60cec8c5c07d86bd1"
    sha256 cellar: :any, x86_64_linux:      "b8e0bb8a79b85471d62fdb290d786f241adc89041459532af1d7c588c9acb891"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  link_overwrite "lib/libmuparser.dylib", "lib/libmuparser.2.dylib"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DENABLE_OPENMP=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <muParser.h>

      double MySqr(double a_fVal) {
        return a_fVal*a_fVal;
      }

      int main() {
        using namespace mu;

        try {
          double fVal = 1;
          Parser p;
          p.DefineVar("a", &fVal);
          p.DefineFun("MySqr", MySqr);
          p.SetExpr("MySqr(a)*_pi+min(10,a)");

          for (std::size_t a=0; a<100; ++a)
          {
            fVal = a;  // Change value of variable a
            std::cout << p.Eval() << std::endl;
          }
        } catch (Parser::exception_type &e) {
          std::cout << e.GetMsg() << std::endl;
        }

        return 0;
      }
    CPP

    system ENV.cxx, "-std=c++11", "test.cpp", "-o", "test", "-I#{include}", "-L#{lib}", "-lmuparser"
    system "./test"
  end
end
