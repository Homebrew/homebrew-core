class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.47/linphone-sdk-5.5.47.tar.bz2"
  sha256 "3354d5afbc90c7d1af4eae7c3524e6c4eaa437b882758e9ffd25d592eddc578f"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "a14230a0cfb1cdde7d64145d12f43127d956c97a8f2fbfee90a98d2f3e2b3d39"
    sha256 cellar: :any, arm64_golden_gate: "4941c9e3f60842e23759679444d3fffe705cbd5d02f818ed6094cbc119c7bdcf"
    sha256 cellar: :any, arm64_tahoe:       "0ae07115de210048e8f96f469b9156925ffd79856a6ac6bb929af1d5d80a9166"
    sha256 cellar: :any, arm64_sequoia:     "dcacde83e6acd4b6e0e52eeb85b000d0f32370cfa6ca945d54cb72fca4f65ea6"
    sha256 cellar: :any, arm64_linux:       "5d1da7b6a7382e69275504d25154c372af67ccb69d5c12535f11addec95183b7"
    sha256 cellar: :any, x86_64_linux:      "57e9ca55cb019fbf8196d535cf686f81325918804e203f2d6d68f929d2cd1aaa"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  deny_network_access!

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
