class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.52/linphone-sdk-5.5.52.tar.bz2"
  sha256 "5954b69944d6847ccb91520b2d1833aee99389c676d7a3b5ad23555829527ea2"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "8e937f207d38b2fe3a14517c74c93a764b250f1defe0ea235be2548dfe9a010a"
    sha256 cellar: :any, arm64_golden_gate: "e65863ecdcd21c2b09e364630f307760c66da88db2b8d5fd3a024a2a7b354c14"
    sha256 cellar: :any, arm64_tahoe:       "d0076243e9765671f7344e118241024e78c84b7ac6a1cbc5ed24a8a138d16c76"
    sha256 cellar: :any, arm64_sequoia:     "0274c77d27d82a2f4598c94db7417630e32db6b150d7594ecbdfd292eced1760"
    sha256 cellar: :any, arm64_linux:       "39de47c3ca798732bcab4ec9f86f652b6c82b244bc644eeabf9ba6957e91102a"
    sha256 cellar: :any, x86_64_linux:      "67d2511aa7657b4e479f2a24b14d9ed63061adf731142f332923092e6d889a5c"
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
