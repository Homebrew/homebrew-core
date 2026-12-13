class Cpi < Formula
  desc "Tiny c++ interpreter"
  homepage "https://treefrogframework.github.io/cpi/"
  url "https://github.com/treefrogframework/cpi/archive/refs/tags/v2.2.5.tar.gz"
  sha256 "5a59c1b7a41312278ad9207bfa5ea27e2a21c2de80096687900a36f9762ade0e"
  license "MIT"
  head "https://github.com/treefrogframework/cpi.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "df503dc20a1b5f276ad704e6b2ed4c98faebe3b84c645f7dc5c6c16b7b349ba0"
    sha256 cellar: :any, arm64_golden_gate: "0a0a3cb585afb701e3061fb295f5478d147aa5a83e429056ede23cb4fce33860"
    sha256 cellar: :any, arm64_tahoe:       "0a0a3cb585afb701e3061fb295f5478d147aa5a83e429056ede23cb4fce33860"
    sha256 cellar: :any, arm64_sequoia:     "e266e838e9e71d2d830cd7edb0be403da605488e839b98b20ef02d113f1f8133"
    sha256 cellar: :any, arm64_linux:       "123cf3d2a60d30566863a81af316bf402ed3d646453e77836ee5a0810d891434"
    sha256 cellar: :any, x86_64_linux:      "7eb5da19dad6a1a6191803737562e98d4624adb171679b94a32e54d3b4827cb3"
  end

  depends_on "qtbase"

  uses_from_macos "llvm"

  deny_network_access!

  def install
    system "qmake", "CONFIG+=release", "target.path=#{bin}"
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test1.cpp").write <<~CPP
      #include <iostream>
      int main()
      {
        std::cout << "Hello world" << std::endl;
        return 0;
      }
    CPP

    # cpi changes the terminal mode of stdin, which stops it with SIGTTOU on the PTY used by `brew test`
    assert_match "Hello world", shell_output("#{bin}/cpi #{testpath}/test1.cpp")

    (testpath/"test2.cpp").write <<~CPP
      #include <iostream>
      #include <cmath>
      #include <cstdlib>
      int main(int argc, char *argv[])
      {
          if (argc != 2) return 0;

          std::cout << sqrt(atoi(argv[1])) << std::endl;
          return 0;
      }
      // CompileOptions: -lm
    CPP

    assert_match "1.41421", shell_output("#{bin}/cpi #{testpath}/test2.cpp 2")
  end
end
