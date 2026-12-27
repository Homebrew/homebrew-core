class Libplctag < Formula
  desc "Portable and simple API for accessing AB PLC data over Ethernet"
  homepage "https://github.com/libplctag/libplctag"
  url "https://github.com/libplctag/libplctag/archive/refs/tags/v2.7.4.tar.gz"
  sha256 "0dfef676d53fbb2ca156551e6765010f4c81e58e2087f047002d82d7d0b95822"
  license any_of: ["LGPL-2.0-or-later", "MPL-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e12ab7c6f2a4a35570cb4581791ed7b4d0ad257bf1af2df8c5e09c0208c4a69c"
    sha256 cellar: :any, arm64_golden_gate: "75e0ec3de6e072d97ec65fc95f0f36e2d33d9224bb7b6d75986a0136a3815a55"
    sha256 cellar: :any, arm64_tahoe:       "1d4023f47db16670cef22781b739b02fd01dcf0589a8fdbed1c2b989f2fd5aa6"
    sha256 cellar: :any, arm64_sequoia:     "f1e8b5d865a71d3c558235d60270019e0547605293f8b65e8fc8b011cfb3756c"
    sha256 cellar: :any, arm64_linux:       "6579a8fa1fef2a7fc15261292330dbfe08178177349a9339e727e9eb5c8e7afe"
    sha256 cellar: :any, x86_64_linux:      "a8dc002c27d6f1e855cd88c9e04df35e43bd0d6401ecd4263be435eeec75e175"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Vendored libyafl uses MAP_ANONYMOUS which requires _GNU_SOURCE on Linux
    ENV.append "CFLAGS", "-D_GNU_SOURCE" if OS.linux?
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <libplctag.h>

      int main(int argc, char **argv) {
        int32_t tag = plc_tag_create("protocol=ab_eip&gateway=192.168.1.42&path=1,0&cpu=LGX&elem_size=4&elem_count=10&name=myDINTArray", 1);
        if (!tag) abort();
        plc_tag_destroy(tag);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-L#{lib}", "-lplctag", "-o", "test"
    system "./test"
  end
end
