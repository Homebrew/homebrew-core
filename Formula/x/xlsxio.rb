class Xlsxio < Formula
  desc "C library for reading values from and writing values to .xlsx files"
  homepage "https://github.com/brechtsanders/xlsxio"
  url "https://github.com/brechtsanders/xlsxio/archive/refs/tags/0.2.38.tar.gz"
  sha256 "ad17f929265895e1e7f5126a0fd43c972c5797ce7c76c7fe100536718a208bb5"
  license "MIT"
  head "https://github.com/brechtsanders/xlsxio.git", branch: "master"

  bottle do
    manifest_sha256 "b3f2fe49399614856d5a9dc05f8c6d8d7a581c206ca957af41581b13720ddd54"
    sha256 cellar: :any, arm64_golden_gate: "8d596c33e14cb758eb25deaa3f46419aac3cd8a5dc18a87158ee286dd18b0643"
    sha256 cellar: :any, arm64_tahoe:       "47fbc6f11fa32aba5b39e69b2d53e832740df97ab5741a9291cf8a22d2a2b3a3"
    sha256 cellar: :any, arm64_sequoia:     "2717cae1c1cb9244d0bcce514fc8f8386a7b14f8449c228ab6647faa35928799"
    sha256 cellar: :any, arm64_linux:       "0b32987b1cd070b885ca00fe09d09c2648137c65ab9266a135a3995f6c7ceb06"
    sha256 cellar: :any, x86_64_linux:      "d395d0836aae4805bdec0d5a25866c859d5078b5ec58e0904f007faeae934491"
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
