class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.46/linphone-sdk-5.5.46.tar.bz2"
  sha256 "fb24f44004507f29fbffc5c79379b96fd96fd753920f07b4f36cea37e5e198b8"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "96595715d1880a57d8c347b4a2c9f681c65d97af27cb0c4d7d5e5fbc9b194b18"
    sha256 cellar: :any, arm64_golden_gate: "3fa1f36285f64555214fe9bbd13ba4954cea1f7d6f841f49a47364058bb79a0f"
    sha256 cellar: :any, arm64_tahoe:       "a99b3559acf0175d59b2db14895537bc6b75a40236dee7251d9c2a253b327cc8"
    sha256 cellar: :any, arm64_sequoia:     "a0f67c4d72f8c53a2f721f613a8a6f5154d62f82891b76d2c519762cb9550e0d"
    sha256 cellar: :any, arm64_linux:       "35efdf68f640ba76ade0a8dc7922ac16c728ec3e68584c624932390c262766aa"
    sha256 cellar: :any, x86_64_linux:      "e36a55e3bd3d7014a515d58eb9745c1211bb78fd79faa0ce2a9bd805a5a25190"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  def install
    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DENABLE_MBEDTLS=OFF
      -DENABLE_OPENSSL=ON
      -DENABLE_TESTS_COMPONENT=OFF
    ]

    system "cmake", "-S", "bctoolbox", "-B", "build_bctoolbox", *args, *std_cmake_args
    system "cmake", "--build", "build_bctoolbox"
    system "cmake", "--install", "build_bctoolbox"
    prefix.install "bctoolbox/LICENSE.txt" => "LICENSE-bctoolbox.txt"

    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DENABLE_DOC=OFF
      -DENABLE_UNIT_TESTS=OFF
    ]
    args << "-DCMAKE_INSTALL_RPATH=#{frameworks}" if OS.mac?

    system "cmake", "-S", "ortp", "-B", "build_ortp", *args, *std_cmake_args
    system "cmake", "--build", "build_ortp"
    system "cmake", "--install", "build_ortp"
  end

  test do
    (testpath/"test.c").write <<~C
      #include "ortp/logging.h"
      #include "ortp/rtpsession.h"
      #include "ortp/sessionset.h"
      int main()
      {
        ORTP_PUBLIC void ortp_init(void);
        return 0;
      }
    C
    linker_flags = OS.mac? ? %W[-F#{frameworks} -framework ortp] : %W[-L#{lib} -lortp]
    system ENV.cc, "test.c", "-o", "test", "-I#{include}", *linker_flags
    system "./test"
  end
end
