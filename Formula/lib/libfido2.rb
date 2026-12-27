class Libfido2 < Formula
  desc "Provides library functionality for FIDO U2F & FIDO 2.0, including USB"
  homepage "https://developers.yubico.com/libfido2/"
  url "https://github.com/Yubico/libfido2/archive/refs/tags/1.17.0.tar.gz"
  sha256 "ace062d14a482ff9325410ff63d06c8b5fe87e79ebc18dda07add2bc0188c77f"
  license "BSD-2-Clause"
  revision 2
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "f257c60b8672d5d3cff1ec784a7a269fc57825af67404cb3e928bd45fbd622bc"
    sha256 cellar: :any, arm64_golden_gate: "6304936be17ebf6ed6e78939c77d4a5d94add08f56671e9060b28cbfe065ff5b"
    sha256 cellar: :any, arm64_tahoe:       "c2b99cfa82ada898b5da5a022c5bf32caad7902cb8c4d318b2c45f2192a4c02e"
    sha256 cellar: :any, arm64_sequoia:     "4a68ae3978c06b6fe3bbbd0755826bb37e6486df1255f6393a8bb59680b45df9"
    sha256 cellar: :any, arm64_linux:       "67744a88f4cd7d903437a9aa7b6367986041419dbf6916caa12c2f1ddd2c7966"
    sha256 cellar: :any, x86_64_linux:      "2abd53720fc3e725f0cc5b91d15a8a65c16914fa296cf6377b916b2a52c94e4e"
  end

  depends_on "cmake" => :build
  depends_on "mandoc" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libcbor"
  depends_on "openssl@4"

  on_linux do
    depends_on "systemd" # for libudev
    depends_on "zlib-ng-compat"
  end

  # Accept empty attStmt maps with libcbor 0.15. Remove after an upstream release includes this fix.
  patch do
    url "https://github.com/Yubico/libfido2/commit/e1acca6c14a16331931e7cfb8e00ffcbc9f264ac.patch?full_index=1"
    sha256 "5db749d482777d6cecdb2e5c601fcba40b95846defa9d11d9d7140d7cc63bda5"
    type :backport
    resolves "https://github.com/Yubico/libfido2/pull/1018"
  end

  deny_network_access!

  def install
    args = OS.linux? ? ["-DUDEV_RULES_DIR=#{lib}/udev/rules.d"] : []

    system "cmake", "-S", ".", "-B", ".", *args, *std_cmake_args
    system "cmake", "--build", "."
    system "cmake", "--build", ".", "--target", "man_symlink_html"
    system "cmake", "--build", ".", "--target", "man_symlink"
    system "cmake", "--install", "."
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stddef.h>
      #include <stdio.h>
      #include <fido.h>

      int main(void) {
        fido_init(FIDO_DEBUG);
        // Attempt to enumerate up to five FIDO/U2F devices. Five is an arbitrary number.
        size_t max_devices = 5;
        fido_dev_info_t *devlist;
        if ((devlist = fido_dev_info_new(max_devices)) == NULL)
          return 1;
        size_t found_devices = 0;
        int error;
        if ((error = fido_dev_info_manifest(devlist, max_devices, &found_devices)) == FIDO_OK)
          printf("FIDO/U2F devices found: %s\\n", found_devices ? "Some" : "None");
        fido_dev_info_free(&devlist, max_devices);

        fido_cred_t *cred = fido_cred_new();
        static const unsigned char empty_map[] = { 0xa0 };
        if (cred == NULL || fido_cred_set_attstmt(cred, empty_map, sizeof(empty_map)) != FIDO_OK)
          return 1;
        fido_cred_free(&cred);
      }
    C

    flags = shell_output("pkgconf --cflags --libs libfido2").chomp.split
    system ENV.cc, "test.c", "-I#{include}", "-o", "test", *flags
    system "./test"
  end
end
