class Libupnp < Formula
  desc "Portable UPnP development kit"
  homepage "https://pupnp.sourceforge.io/"
  url "https://github.com/pupnp/pupnp/releases/download/release-22.3.0/libupnp-22.3.0.tar.bz2"
  sha256 "b4534740811d646d990f21e09cbff68da48f63a1bb27f6212b1a08a9ab309e5d"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fd516b6d41e962715b7209b4eb643211f6c130cd80a2bcc8b6b925197d50819e"
    sha256 cellar: :any, arm64_golden_gate: "1b66e41e474827c1571bf66a355bce4ffda859955f28cc37454a81d5e44a1e3d"
    sha256 cellar: :any, arm64_tahoe:       "1c622ece6cc4903cea832584ad652abca4e2ea35fb38ad057246b0394f703d1d"
    sha256 cellar: :any, arm64_sequoia:     "96d54d380fc491e96c39477d033fcf23ddc59ad6d1153cce6616abfe0afca42f"
    sha256 cellar: :any, arm64_linux:       "c5d881f63c9cdd5407c2b1098313e2454f713c125538b82909e3542bc0cbce66"
    sha256 cellar: :any, x86_64_linux:      "0440501938e372544b41bcb3d031752294488e221133222576a64a3be6fd7828"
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
