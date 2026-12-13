class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.48/linphone-sdk-5.5.48.tar.bz2"
  sha256 "f76f9e9594cfe255be1359f1db1feaa31510f8d6acf4f0c2299b40745d1f6d73"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "9b958b1aeb3ab63a21cb87564d75941c79e86bc254e2b9e7e474d7828c335cb1"
    sha256 cellar: :any, arm64_golden_gate: "a80c48d56998839aed354942b6390d4d240a41d7b0a520f62547e0be37bc498a"
    sha256 cellar: :any, arm64_tahoe:       "50d5ddb46895ebc42017f0619fd76719c64e685c0bfdaa0393ccd551ee5efcbe"
    sha256 cellar: :any, arm64_sequoia:     "aa9a1a5ed092f9aa28ed107667769509baf95e25591666e934430cf1ab316250"
    sha256 cellar: :any, arm64_linux:       "39a9dc74158a465e3970344f7f0231b45788289dd08bf3c6100accf7f06787e0"
    sha256 cellar: :any, x86_64_linux:      "6e451e0969807c52087c37798d5a06f702358488af363e01af18fb0b811cd7ff"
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
