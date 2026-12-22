class Xlsxio < Formula
  desc "C library for reading values from and writing values to .xlsx files"
  homepage "https://github.com/brechtsanders/xlsxio"
  url "https://github.com/brechtsanders/xlsxio/archive/refs/tags/0.2.39.tar.gz"
  sha256 "bf62dd1b715df488919dfa63a225bb028ef2584ec456baff8856cd4049a7ffa5"
  license "MIT"
  head "https://github.com/brechtsanders/xlsxio.git", branch: "master"

  bottle do
    manifest_sha256 "5ae39e3260693228fe9cef26c45c669cbca894e2b0bb1ff788f679f1a599395e"
    sha256 cellar: :any, arm64_golden_gate: "1921f028c338c9628a5a7b8626acf0505298b5786637c4cd1e4dd47b7c57b3f4"
    sha256 cellar: :any, arm64_tahoe:       "160842937531c76ee0ff20dd83512e58013b42e1103411d3b82e1e309c139dc6"
    sha256 cellar: :any, arm64_sequoia:     "2434494f29f8f1e3f1a6f023b2445c678a7fc9f6d5a0fa0b07571882b90f64ba"
    sha256 cellar: :any, arm64_linux:       "e68ee565499cefd28a02d97583cf6654e1ab5d4e0257ffa124c3405fc037445a"
    sha256 cellar: :any, x86_64_linux:      "94899cbcab1ffd122ee00c53d0e6a0928c5e1f7ec7e55257a1006013e9b2ba2e"
  end

  depends_on "libzip"
  uses_from_macos "expat"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "V=1", "WITH_LIBZIP=1"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <stdio.h>
      #include <unistd.h>
      #include <xlsxio_read.h>
      #include <xlsxio_write.h>

      int main() {
        xlsxiowriter handle;
        if ((handle = xlsxiowrite_open("myexcel.xlsx", "MySheet")) == NULL) {
          return 1;
        }
        return xlsxiowrite_close(handle);
      }
    C

    system ENV.cc, "test.c", "-L#{lib}", "-I#{include}", "-lxlsxio_read", "-lxlsxio_write", "-o", "test"
    system "./test"
    assert_path_exists testpath/"myexcel.xlsx", "Failed to create xlsx file"
  end
end
