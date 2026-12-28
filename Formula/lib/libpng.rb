class Libpng < Formula
  desc "Library for manipulating PNG images"
  homepage "https://www.libpng.org/pub/png/libpng.html"
  url "https://downloads.sourceforge.net/project/libpng/libpng16/1.6.59/libpng-1.6.59.tar.xz"
  sha256 "d80dd2a38a37f803cb9b6ac7b14bd6e74ddc3b654780a8380bdf93523fdb4389"
  license "libpng-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/libpng[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "e6f72dd432fa25e2cd06b8e37d4ef52e7580eab7f4bda651b4a8644cb66e35bd"
    sha256 cellar: :any, arm64_golden_gate: "6ce75fd1640eb87dd7c73e749900c2c29f48ad9b6e8d671d1c7ee8273749c8f4"
    sha256 cellar: :any, arm64_tahoe:       "bf1792d7a60f267ef890b2e21d4b6275b076341db258b62ae6ff7d122d4fbdfe"
    sha256 cellar: :any, arm64_sequoia:     "4a19305bc04b5f483175715848091471f7b710e941c2c8c8f38ad15187758be8"
    sha256 cellar: :any, arm64_linux:       "7a84c6755ea6c5b4df7844e2ed8e8296da3048b32d49c0adb3aba1812064fb6a"
    sha256 cellar: :any, x86_64_linux:      "91ac62d63202e23c5ed584ff81bdabc7c6a8272fc225c94df6f08b1fb7bce866"
  end

  head do
    url "https://github.com/pnggroup/libpng.git", branch: "libpng16"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  on_linux do
    depends_on "zlib-ng-compat"

    # Use Fedora's regenerated test PNG for zlib-ng-compat compression
    resource "pngtest.png" do
      url "https://src.fedoraproject.org/rpms/libpng/raw/49e9a06ca115aaa911dd3419ee79c1870d1428fb/f/pngtest.png"
      sha256 "f925a657a5343cfb724414c01e87afd4d60b1f82a46edc0e11f016a126f84064"
    end
  end

  deny_network_access!

  def install
    resource("pngtest.png").stage(buildpath) if OS.linux?

    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "test"
    system "make", "install"

    # Avoid rebuilds of dependants that hardcode this path.
    inreplace [bin/"libpng-config", lib/"pkgconfig/libpng.pc"].map(&:realpath), prefix, opt_prefix
  end

  test do
    (testpath/"test.c").write <<~C
      #include <png.h>

      int main(void)
      {
        png_structp png_ptr;
        png_ptr = png_create_write_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
        png_destroy_write_struct(&png_ptr, (png_infopp)NULL);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lpng", "-o", "test"
    system "./test"
  end
end
