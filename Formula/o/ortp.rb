class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.51/linphone-sdk-5.5.51.tar.bz2"
  sha256 "ca59b8557a1e5d9f2ec799bd1ce329d70c6b3e334fb9d41d32040f68508c63dc"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "34424875e16737a8fc1e61cb340d46e1b552fb85dfebb7ccbbf1d06b301de363"
    sha256 cellar: :any, arm64_golden_gate: "2b0e372cbc00e220ca498877f6a9d24158f61c04767e86aed9eb0ae1fdac2c4c"
    sha256 cellar: :any, arm64_tahoe:       "ac6d96b547c0ba65c86423e8d25ac4723129752a22c1af79786375dec24deebf"
    sha256 cellar: :any, arm64_sequoia:     "e0a5c8ec2c781c3a6723749f6d37862bedfc87bf47bb0014eebe013e62e21c23"
    sha256 cellar: :any, arm64_linux:       "208d56cc0314eadbdd02f33cb73e0ba2f5b93942c040a65db028b879c71c07ce"
    sha256 cellar: :any, x86_64_linux:      "c428b4016bee53c234375a85a9ec043c40974f8e3864059a448f2a9028ed53d7"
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
