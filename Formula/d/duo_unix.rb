class DuoUnix < Formula
  desc "Two-factor authentication for SSH"
  homepage "https://www.duosecurity.com/docs/duounix"
  url "https://github.com/duosecurity/duo_unix/archive/refs/tags/duo_unix-2.5.0.tar.gz"
  sha256 "0200538aa115bae172d7b045601d301d60bf01852de5229b8ec52f35028be066"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "3f41b45f3480d0e1fb119e251185cf209e521ba9f8db840cf8ad3063f72d59b1"
    sha256 arm64_golden_gate: "ea5aa4ee86cc224aec0ee17c648404c8a853408dc525edc8cd4bf080d4e939d2"
    sha256 arm64_tahoe:       "ed478ef3b387d189fc3941fa967c4eea260a10d5ccbd8121b7ce472babd3e2e0"
    sha256 arm64_sequoia:     "7f3b86a2f1a4ad9d7c569a7d436bbf0d343f90fa332b268c8c031ee4da7b38b5"
    sha256 arm64_linux:       "efb7cf606f5744fcb3f533cddc90927913946c8f50c3fd5ff9347fdcec019c0b"
    sha256 x86_64_linux:      "7d7d6756a7228f617360bd68b5ae9be0adc9a5f441765b56aaf3d393d5924bc1"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    # Darwin declares `strftime_l` in <xlocale.h> rather than <time.h>
    ENV.append_to_cflags "-include xlocale.h" if OS.mac?
    # OpenSSL 4 removed `ASN1_STRING_data`; https://github.com/duosecurity/duo_unix/pull/410 no longer applies
    ENV.append_to_cflags "-DASN1_STRING_data=ASN1_STRING_get0_data"

    File.write("build-date", time.to_i)
    system "./bootstrap"
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--disable-silent-rules",
                          "--sysconfdir=#{etc}",
                          "--includedir=#{include}/duo",
                          "--with-openssl=#{openssl_prefix}",
                          "--with-pam=#{lib}/pam/",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system sbin/"login_duo", "-d", "-c", "#{etc}/login_duo.conf",
                             "-f", "foobar", "echo", "SUCCESS"
  end
end
