class Libupnp < Formula
  desc "Portable UPnP development kit"
  homepage "https://pupnp.sourceforge.io/"
  url "https://github.com/pupnp/pupnp/releases/download/release-22.4.1/libupnp-22.4.1.tar.bz2"
  sha256 "32fa209831eebe09f0bc8ae1fb710c213cc5e63068c706a5f70948f486967070"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ee72c1aae1e694737c6af15cf5375963723ad3b80675bdb4a728e95932ed6b0d"
    sha256 cellar: :any, arm64_golden_gate: "2e7542b30ef9eb07396d6428c902d69685f633afc566d071081a604ff6205c2e"
    sha256 cellar: :any, arm64_tahoe:       "925a255624fde184a898014828ba451ed4098b783e733e8422a4bdab94e6fd8f"
    sha256 cellar: :any, arm64_sequoia:     "f6e692381f55230c7749010cfcefd5344fff390cdd692b24984e67172e6dd4de"
    sha256 cellar: :any, arm64_linux:       "2ca40cdf9ba1e18a150c811ac78970e09b028ec7d2571492b9e783c6e2bc6a42"
    sha256 cellar: :any, x86_64_linux:      "9692bb6fc541d473f3c9751e1960a712ed9e934f916b3e50d63fb66f6e9602c5"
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
