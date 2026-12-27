class Libupnp < Formula
  desc "Portable UPnP development kit"
  homepage "https://pupnp.sourceforge.io/"
  url "https://github.com/pupnp/pupnp/releases/download/release-22.5.0/libupnp-22.5.0.tar.bz2"
  sha256 "da5276d2677dc4e55e19a7860099595dfc123aa89a3d279f9dcc87b0e2b3343b"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e37b87fe43a3cb1d8a27ed4f68515ae59719aa066ff0229472c0b71da5b28f2d"
    sha256 cellar: :any, arm64_golden_gate: "eb6361af6464dd163c71f9af9f41b22580075607c129980c1ff8c55e7082f291"
    sha256 cellar: :any, arm64_tahoe:       "592c80bd6c74400a4c365cc5d8741199a60a69a6880ee7921dd13b8eea36e75b"
    sha256 cellar: :any, arm64_sequoia:     "1d8e4863249fb811301469484773f147427dcef965ffeabd13337910a0917c0d"
    sha256 cellar: :any, arm64_linux:       "7cd30d0d4e26cb9bd138b4dc06a3642d1bec5c2f080b09e408f6488042750d9c"
    sha256 cellar: :any, x86_64_linux:      "746e4b0ca90553a7865bf252c5787fd7fd798ce4656ed8fbc66fd7e80072aaaa"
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
