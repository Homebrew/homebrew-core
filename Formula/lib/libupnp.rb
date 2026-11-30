class Libupnp < Formula
  desc "Portable UPnP development kit"
  homepage "https://pupnp.sourceforge.io/"
  url "https://github.com/pupnp/pupnp/releases/download/release-22.2.7/libupnp-22.2.7.tar.bz2"
  sha256 "1fc95299ea381002fc7bb63c1970e2dc964d65e430ba5eb7e450a9f7735d71a8"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ccbc7e983dad8d4d666c81cd7d25ffacb6d1941790324ab68e3c06b7c24a3dbd"
    sha256 cellar: :any, arm64_golden_gate: "234bd31f99fb927252ce2bf2decb74ab5004ba9349bc5208f763e142c97990ed"
    sha256 cellar: :any, arm64_tahoe:       "252f21fd60580f97f97085d7c0e6a17f6077088a0002739d6372386fb8b219e6"
    sha256 cellar: :any, arm64_sequoia:     "6a81c4407139387b6fad9bfb97e4f3216160198cabd66d3c3f80880f2dc24d29"
    sha256 cellar: :any, arm64_linux:       "472c0df801ddd286194df075d540e76fc1b7103d397db0f5012896c50e63a0b1"
    sha256 cellar: :any, x86_64_linux:      "00757bfef2e23bf57e820820c8bc0a958453f7762759ed775ef2d063a26a933c"
  end

  depends_on "cmake" => :build

  allow_network_access! :test

  def install
    # https://github.com/llvm/llvm-project/issues/65557
    if OS.mac? && DevelopmentTools.clang_build_version < 1700
      inreplace "upnp/src/genlib/miniserver/miniserver.c", "switch (gMServState)",
                                                           "switch ((MiniServerState)gMServState)"
    end

    system "cmake", "-S", ".", "-B", "build",
                    "-DUPNP_BUILD_SAMPLES=OFF",
                    "-DUPNP_ENABLE_TESTING=OFF",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <upnp.h>
      #include <upnpconfig.h>
      #include <stdio.h>
      int main(void) {
        printf("UPNP_VERSION_STRING = \\"%s\\"\\n", UPNP_VERSION_STRING);
        int rc = UpnpInit2(NULL, 0);
        if (rc == UPNP_E_SUCCESS) {
          printf("UPnP Initialized OK\\n");
          UpnpFinish();
        }
        return rc;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-I#{include}/upnp", "-L#{lib}", "-lupnp"
    output = shell_output("./test")
    assert_match "UPNP_VERSION_STRING = \"#{version}\"", output
    assert_match "UPnP Initialized OK", output
  end
end
