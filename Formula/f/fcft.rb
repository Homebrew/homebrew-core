class Fcft < Formula
  desc "Simple library for font loading and glyph rasterization"
  homepage "https://codeberg.org/dnkl/fcft"
  url "https://codeberg.org/dnkl/fcft/releases/download/3.4.1/fcft-3.4.1.tar.gz"
  sha256 "710b72975778fdeeb4103eff2413f4487fc68938d370f63f2fd39aa914743203"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "a8224516d890e64cb24a7f82a44278298b9cd95953b05aba78b34ebf7f9b88b0"
    sha256 cellar: :any, arm64_linux:  "f3883850c1c0121bc3b07e632354000a4df77d760613e27b2295a26be771dcb0"
    sha256 cellar: :any, x86_64_linux: "15dbc1e7af576d85327c43bbf0acd6b9cbabc7c7f73602ea03ceed07517b17a3"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "scdoc" => :build
  depends_on "tllist" => :build

  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "harfbuzz"
  depends_on :linux
  depends_on "pixman"
  depends_on "resvg"
  depends_on "utf8proc"

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Ddocs=enabled", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"

    pkgshare.install "example"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <fcft/fcft.h>

      int main() {
        printf("%u", fcft_capabilities());
      }
    C

    pixman = Formula["pixman"]
    utf8proc = Formula["utf8proc"]

    flags = %W[
      -I#{include}
      -I#{pixman.include}/pixman-1
      -I#{utf8proc.include}
      -L#{lib}
      -L#{pixman.lib}
      -L#{utf8proc.lib}
      -lfcft
      -lpixman-1
      -lutf8proc
    ]

    system ENV.cc, "test.c", "-o", "test", *flags
    assert_equal "15", shell_output("./test")
  end
end
