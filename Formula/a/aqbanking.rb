class Aqbanking < Formula
  desc "Generic online banking interface"
  homepage "https://www.aquamaniac.de/rdm/projects/aqbanking"
  url "https://www.aquamaniac.de/rdm/attachments/download/654/aqbanking-6.9.2.tar.gz"
  sha256 "244b5f7a139f829928f5cdc3f5f7488517b3e8aa63625a92741c3efc1892bb3f"
  license "GPL-2.0-or-later"
  revision 4

  livecheck do
    url "https://www.aquamaniac.de/rdm/projects/aqbanking/files"
    regex(/href=.*?aqbanking[._-](\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "e0df21abf84a9831dbfc56a4ee5cc06c728b091226cbe808a9c50b66c38ed72f"
    sha256 arm64_golden_gate: "06cfbde378a5ee4352c069c06c527e71c201f4767a78e3bc21eda9b7d9ae118f"
    sha256 arm64_tahoe:       "777f8209b00abbdb77d66f5f56ad68bac8ec5b5acdc4656e6edc2a75d157bc1c"
    sha256 arm64_sequoia:     "be4c757e2474aa88fd185c62e016e7e841c082cff56c2261833e7266a3c551ed"
    sha256 arm64_linux:       "95d69436c7ca3d05fe63a752da44a36d18aabfe86c51f0c3f11f2136627dbf49"
    sha256 x86_64_linux:      "07790c431996493c05b6a41cd850d1ae5ad76bd2c983f52eaf3c92964573f0de"
  end

  depends_on "gmp"
  depends_on "gwenhywfar"
  depends_on "libxml2"
  depends_on "libxmlsec1"
  depends_on "pkgconf" # aqbanking-config needs pkg-config for execution

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.deparallelize
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac? # avoid openssl linkage

    inreplace "aqbanking-config.in.in", "@PKG_CONFIG@", "pkg-config"
    system "./configure", "--enable-cli", *std_configure_args
    # This is banking software, so let's run the test suite.
    system "make", "check"
    system "make", "install"
  end

  test do
    ENV["TZ"] = "UTC"
    context = "balance.ctx"
    (testpath/context).write <<~EOS
      accountInfoList {
        accountInfo {
          char bankCode="110000000"
          char accountNumber="000123456789"
          char iban="US44110000000000123456789"
          char bic="BYLADEM1001"
          char currency="USD"

          balanceList {
            balance {
              char date="20221212"
              char value="-11096%2F100%3AUSD"
              char type="booked"
            } #balance
          } #balanceList
        } #accountInfo
      } #accountInfoList
    EOS

    match = "110000000 000123456789 12.12.2022 -110.96 US44110000000000123456789 BYLADEM1001"
    out = shell_output("#{bin}/aqbanking-cli -D .aqbanking listbal " \
                       "-T '$(bankcode) $(accountnumber) $(dateAsString) " \
                       "$(valueAsString) $(iban) $(bic)' < #{context}")
    assert_match match, out.gsub(/\s+/, " ")
  end
end
