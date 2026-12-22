class Ortp < Formula
  desc "Real-time transport protocol (RTP, RFC3550) library"
  homepage "https://linphone.org/"
  url "https://gitlab.linphone.org/BC/public/linphone-sdk/-/archive/5.5.51/linphone-sdk-5.5.51.tar.bz2"
  sha256 "ca59b8557a1e5d9f2ec799bd1ce329d70c6b3e334fb9d41d32040f68508c63dc"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://gitlab.linphone.org/BC/public/linphone-sdk.git", branch: "master"

  bottle do
    manifest_sha256 "a58fd9916bf50e42894c8b87e1a131027ee7f2e3d11be70b360ec86bb845ffd8"
    sha256 cellar: :any, arm64_golden_gate: "cdc56becbaa986e1454d38c344d97568daa8b73fc085238c7507eb5a99cbb4c7"
    sha256 cellar: :any, arm64_tahoe:       "45b67714b0520c10eb833b4936f660e885e9b47a29a32b1216f961c4211b85a1"
    sha256 cellar: :any, arm64_sequoia:     "b0e7bf177c4728b53d7144edb1d8c3aa26d9d6ee37adeba072100a58d1dd1090"
    sha256 cellar: :any, arm64_linux:       "30a5131051ad9534581e5a6dc12bddfb622682f76d86d0410a3da2a4bef8889f"
    sha256 cellar: :any, x86_64_linux:      "54810535538b3f6f6ba88cef1c25ee9b70a62a2029966a8114d88c2414b14b3b"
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
