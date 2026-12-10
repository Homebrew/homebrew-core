class Libupnp < Formula
  desc "Portable UPnP development kit"
  homepage "https://pupnp.sourceforge.io/"
  url "https://github.com/pupnp/pupnp/releases/download/release-22.4.0/libupnp-22.4.0.tar.bz2"
  sha256 "d1d647e749f844307bac577ab562aae9c5d8f3b403371483f85f53e3a4879ce6"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b64ee96b8dd03289a53d633b91f458aab6601bb0bf4a6a58132b2e32711595a7"
    sha256 cellar: :any, arm64_golden_gate: "95908003c3f76b6ced5d60fcd0cfaab7fb848f7609337fbf305fe5744fdd5eb2"
    sha256 cellar: :any, arm64_tahoe:       "f5d60a42f09c6b45a284f7a630587c0b55def664c38f9b1571a97c02217eae8a"
    sha256 cellar: :any, arm64_sequoia:     "caab5bfac194010fe3f6febc870a47fda5b10ccdb8dc158cc75c21275364ebc9"
    sha256 cellar: :any, arm64_linux:       "1a3a4e61de37f687d10ab142f5710d4e7aed195f606b38303b5ebffbd4fbe06c"
    sha256 cellar: :any, x86_64_linux:      "192a1f26ceb3f9ecfbf237e858604102628856b0b892133ba20c545a18cd5d31"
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
