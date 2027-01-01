class Gklib < Formula
  desc "Library of various helper routines and frameworks"
  homepage "https://github.com/KarypisLab/GKlib"
  url "https://github.com/KarypisLab/GKlib/archive/refs/tags/v0.0.1.tar.gz"
  sha256 "9ab4e0b4c3e06fde1de5b83991b9bcd9a3f424e8fe435e46020045fdc8a8e2b9"
  license all_of: ["Apache-2.0", "LGPL-2.1-or-later", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DSHARED=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <GKlib.h>
      #include <stdio.h>

      int main(void) {
        gk_zusrand(0);
        printf("%zu", gk_zurand());
        return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lGKlib"
    system "./test"
  end
end
