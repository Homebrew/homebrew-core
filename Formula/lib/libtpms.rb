class Libtpms < Formula
  desc "Library for software emulation of a Trusted Platform Module"
  homepage "https://github.com/stefanberger/libtpms"
  url "https://github.com/stefanberger/libtpms/archive/refs/tags/v0.10.3.tar.gz"
  sha256 "624b1bb12f0c491c1bcad7ea5255997a3b2620a05daae3d6ad0f803891cb4723"
  license "BSD-2-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "3f58a78c5d0365d9d91b34a318b1647c4c9bc100f2fc8c035c086587f45bde8d"
    sha256 cellar: :any, arm64_golden_gate: "465248067399a5adb4f948f31f35acf10da912b3c3b1ef93dd95bd9e97f0af20"
    sha256 cellar: :any, arm64_tahoe:       "7d749e1ec06ad8e31c8f567f1aa2b5535924f22fd2c182dec0884defa0240e1e"
    sha256 cellar: :any, arm64_sequoia:     "051409983598aa28efd5f9ca4e7341c5e164c02456b88b82727952831cbda191"
    sha256 cellar: :any, arm64_linux:       "f32eebdcc2736a854e8b9cb8d7c18227bd43b42c4e6d7071463014d72a81bea7"
    sha256 cellar: :any, x86_64_linux:      "48c3216b5255c27441957dbf92ec029813777cef5e9ecaafa0f7d213696caab1"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "./autogen.sh", "--with-openssl", "--with-tpm2", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <libtpms/tpm_library.h>

      int main()
      {
          TPM_RESULT res = TPMLIB_ChooseTPMVersion(TPMLIB_TPM_VERSION_2);
          if (res) {
              TPMLIB_Terminate();
              return 1;
          }
          return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-ltpms", "-o", "test"
    system "./test"
  end
end
