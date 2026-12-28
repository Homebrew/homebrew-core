class Fcft < Formula
  desc "Simple library for font loading and glyph rasterization"
  homepage "https://codeberg.org/dnkl/fcft"
  url "https://codeberg.org/dnkl/fcft/releases/download/3.4.0/fcft-3.4.0.tar.gz"
  sha256 "9af88320bad62b6d75dccd47700ec2549d769c2c56d8577387fa10776265d308"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "706c2f507d812ea0342f71b439ec5b03a0b22f90cd79f1b2ad12363d5c7ff14f"
    sha256 cellar: :any, arm64_linux:  "52c80297433001f291d71f424c62f5dd2f8ef2e03a5e7e2b29d76d6c89adb36e"
    sha256 cellar: :any, x86_64_linux: "becc89d389e00085a6de31d67dac87f434eaba0d082660fcdb34e8f3d1174ee4"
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
