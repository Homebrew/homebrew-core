class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.53/linphone-sdk-5.5.53.tar.bz2"
  sha256 "6d161ea4b4bacdce8b9e6221301626a4e9304118c530113b705b64565dacdf25"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "c7ce8db2b5bf70c1bb17a53c3eadeb8b6bd997846f21ed3b0c61e3f16ed7f823"
    sha256 cellar: :any, arm64_golden_gate: "943fbb78652d780f82d7adfce5e5b0413b6c908b393a412267153613939defc3"
    sha256 cellar: :any, arm64_tahoe:       "365580da0deeca32e8ad2857020d4ea1a52e0fd2b96a99877a3f662699208437"
    sha256 cellar: :any, arm64_sequoia:     "ec2aad76dfb0a421108051c3f001a37f95830d399fcb69a7753f77b2bdbc414a"
    sha256 cellar: :any, arm64_linux:       "25790a9309b6899a443958b34e52008b1557f757d8ddffb90e10512f5679c2ca"
    sha256 cellar: :any, x86_64_linux:      "f6f72be4db92067778e1c9b473a94ae0512ab87fcf553e1a7365340719385a04"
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
