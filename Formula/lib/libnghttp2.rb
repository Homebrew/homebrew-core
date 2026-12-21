class Libnghttp2 < Formula
  desc "HTTP/2 C Library"
  homepage "https://nghttp2.org/"
  url "https://github.com/nghttp2/nghttp2/releases/download/v1.72.0/nghttp2-1.72.0.tar.gz"
  mirror "http://fresh-center.net/linux/www/nghttp2-1.72.0.tar.gz"
  mirror "http://fresh-center.net/linux/www/legacy/nghttp2-1.72.0.tar.gz"
  # this legacy mirror is for user to install from the source when https not working for them
  # see discussions in here, https://github.com/Homebrew/homebrew-core/pull/133078#discussion_r1221941917
  sha256 "443b05d6cae9ffe934257d350c6fb93a68d0a082503f09030a08f4b32d798dcd"
  license "MIT"
  compatibility_version 1

  livecheck do
    formula "nghttp2"
  end

  bottle do
    manifest_sha256 "e9dfe7a9f4f69027eda16ee2cb4fa743c5ad056c67bf32cff04070551f7b7886"
    sha256 cellar: :any, arm64_golden_gate: "ab0e383722f337558a573a0a3521c4e430214e0186e5eb818114f38bb4ac851f"
    sha256 cellar: :any, arm64_tahoe:       "dfedc443228d046b7874a2f9e66bb3a9ee178fd110226f546fbcac70f777dbd7"
    sha256 cellar: :any, arm64_sequoia:     "066d2dc9a61119231661882d4ea63be12aa91ce75337c833e64e3486ffc4b0d4"
    sha256 cellar: :any, arm64_linux:       "4fe125c40eabf9b004814dc5c2ae24b03af7bb4afd5ee5657e671eb76e426edd"
    sha256 cellar: :any, x86_64_linux:      "8e99d60023a07c5d1f69269977e115f3bab45d0f6be22792a50105f2f0b8cebb"
  end

  head do
    url "https://github.com/nghttp2/nghttp2.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build

  # These used to live in `nghttp2`.
  link_overwrite "include/nghttp2"
  link_overwrite "lib/libnghttp2.a"
  link_overwrite "lib/libnghttp2.dylib"
  link_overwrite "lib/libnghttp2.14.dylib"
  link_overwrite "lib/libnghttp2.so"
  link_overwrite "lib/libnghttp2.so.14"
  link_overwrite "lib/pkgconfig/libnghttp2.pc"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--enable-lib-only", *std_configure_args
    system "make", "-C", "lib"
    system "make", "-C", "lib", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <nghttp2/nghttp2.h>
      #include <stdio.h>

      int main() {
        nghttp2_info *info = nghttp2_version(0);
        printf("%s", info->version_str);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lnghttp2", "-o", "test"
    assert_equal version.to_s, shell_output("./test")
  end
end
