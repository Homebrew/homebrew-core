class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.49/linphone-sdk-5.5.49.tar.bz2"
  sha256 "7657f24615dc69d535c8bbab288d8ba0d1a922f7d3bcecacfc3b0657be8b71f6"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "cfec8ac87cf35b3d5985190ea1fb6a988cf8d6668dc6f0deeca19f061d2b0a84"
    sha256 cellar: :any, arm64_golden_gate: "cb564e8765efbfd71f8efcdfc8f2358e11b787de47af8e4a1193cf611ebd1dda"
    sha256 cellar: :any, arm64_tahoe:       "97f0e8acb0b1eb1f57b250bdb42c45ad92613fbbf32b9c20d085da9016c09296"
    sha256 cellar: :any, arm64_sequoia:     "72127aaa79819cd81b765cd25dc13d9f898b61ec97baf059f90dfdee800f7d68"
    sha256 cellar: :any, arm64_linux:       "3dc23b737bc30a92f8980848f890cdb1da03d16c4986d0864223c8d76cf6b5b1"
    sha256 cellar: :any, x86_64_linux:      "4bcb355fc20a5552289a2b89c4b5b4212b4cf12e50f18e213d7e87e3fd14b16c"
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
