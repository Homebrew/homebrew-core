class Libplctag < Formula
  desc "Portable and simple API for accessing AB PLC data over Ethernet"
  homepage "https://github.com/libplctag/libplctag"
  url "https://github.com/libplctag/libplctag/archive/refs/tags/v2.7.3.tar.gz"
  sha256 "e7d4b6571c1e71ab64daecb933a053feb3f898a5397b80e72363b9dc90e7aae4"
  license any_of: ["LGPL-2.0-or-later", "MPL-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6f0ba3a0ae4a95e5c908547fb530d9a215c59534ab852b23e0dc3b82b8bf6bcb"
    sha256 cellar: :any, arm64_golden_gate: "f7cc2e1032bd267ba735d6c680b7e6f5ffddc16d8fb14f039383cd7808198c39"
    sha256 cellar: :any, arm64_tahoe:       "a1a4777648a9cdf79275419b2275e6bf9dc0c89ae2d4269f1349da1401b29e1e"
    sha256 cellar: :any, arm64_sequoia:     "c4491a38a9ed5948585b72910083c5581482f3fc9fbf0b701e72a5eb148494df"
    sha256 cellar: :any, arm64_linux:       "8a3df8cdfd65ccf82335ffab36d39f80eab411938db50740f20f85c14a06cdf0"
    sha256 cellar: :any, x86_64_linux:      "fe653c423dab9cb810b19a3a095e355344904264fe42585e4db9ec8e98e37a8f"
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
