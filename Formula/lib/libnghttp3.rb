class Libnghttp3 < Formula
  desc "HTTP/3 library written in C"
  homepage "https://nghttp2.org/nghttp3/"
  url "https://github.com/ngtcp2/nghttp3/releases/download/v1.20.0/nghttp3-1.20.0.tar.xz"
  mirror "http://fresh-center.net/linux/www/nghttp3-1.20.0.tar.xz"
  sha256 "f1a1e398cf4351e9f9949165cb8e5051888762e1c69dc0b0d47deb348d1d7864"
  license "MIT"
  compatibility_version 1
  head "https://github.com/ngtcp2/nghttp3.git", branch: "main"

  bottle do
    manifest_sha256 "126df2732f7f993f8a3d456f77a420335458ce1050695b7ea01ae9429ee6c6ca"
    sha256 cellar: :any, arm64_golden_gate: "ef9861a8c5f4cbe11c0d4b876c3d73bcbffd2a65f2f253eea80f3c9bd9a30a37"
    sha256 cellar: :any, arm64_tahoe:       "d5c366afdfb08dcd5566a5b041aa1ecf7899562623c61abc6c962099332995f8"
    sha256 cellar: :any, arm64_sequoia:     "f2fe70154545c6324dcc2b42b6ae0247a63158b4fd0b66f05dd7f2a5d7deb33c"
    sha256 cellar: :any, arm64_linux:       "778b4892d480fe988ef3c7b44a78ccbb643962db2bb0b5fbc54346585bdbfe8e"
    sha256 cellar: :any, x86_64_linux:      "259548fdbdea17d92c3ef449bcddbd31eaedd8ac8bba35c877c79d0e8cb025ef"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DENABLE_LIB_ONLY=1", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <nghttp3/nghttp3.h>

      int main(void) {
        nghttp3_qpack_decoder *decoder;
        if (nghttp3_qpack_decoder_new(&decoder, 4096, 0, nghttp3_mem_default()) != 0) {
          return 1;
        }
        nghttp3_qpack_decoder_del(decoder);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-I#{include}", "-L#{lib}", "-lnghttp3"
    system "./test"
  end
end
