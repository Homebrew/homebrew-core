class Krb5 < Formula
  desc "Network authentication protocol"
  homepage "https://web.mit.edu/kerberos/"
  url "https://kerberos.org/dist/krb5/1.22/krb5-1.22.4.tar.gz"
  mirror "http://fresh-center.net/linux/misc/krb5-1.22.4.tar.gz"
  sha256 "f5e132ab96875c4baeadaa14073ee90c10af30da69c1be931a19410fd47cd06d"
  # From Fedora: https://src.fedoraproject.org/rpms/krb5/blob/rawhide/f/krb5.spec
  license all_of: [
    "BSD-2-Clause",
    "BSD-2-Clause-first-lines",
    "BSD-3-Clause",
    "BSD-4-Clause",
    "Brian-Gladman-2-Clause",
    "CMU-Mach-nodoc",
    "FSFULLRWD",
    "HPND",
    "HPND-export2-US",
    "HPND-export-US",
    "HPND-export-US-acknowledgement",
    "HPND-export-US-modify",
    "ISC",
    "MIT",
    "MIT-CMU",
    "OLDAP-2.8",
    "OpenVision",
    any_of: ["BSD-2-Clause", "GPL-2.0-or-later"],
  ]
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/Current release: .*?>krb5[._-]v?(\d+(?:\.\d+)+)</i)
  end

  bottle do
    manifest_sha256 "ec769b4eed58502865fbcaca6c6363da94b88e025ace9c94272a1df180371bd3"
    sha256 arm64_golden_gate: "1cf1044ff64af758d10481e8b8493f4644ed617873c0aff8713f4d46b2784d25"
    sha256 arm64_tahoe:       "a9eaa8f6695ca427547fe21f2e5e9d538d99c79b62474b0e5b37c5616d2c6a53"
    sha256 arm64_sequoia:     "cfed38fb8d3610cf15bfd96f9a7a6de64f899af16c97ab49a34e2f0d82bb8116"
    sha256 arm64_linux:       "8ce5df58627369f02f03f46e52d6bb624622ceec1f70150f28cbb6087d51cfc0"
    sha256 x86_64_linux:      "59fd585fd9f41e6488adc827d99478ba831bb9e19cfa74a99a5f6af999309fca"
  end

  keg_only :provided_by_macos

  depends_on "openssl@4"

  uses_from_macos "bison" => :build

  on_linux do
    depends_on "keyutils"
  end

  deny_network_access!

  def install
    cd "src" do
      # OpenSSL 4.1 returns const pointers from X509_get_ext() and X509_get_subject_name().
      inreplace "plugins/tls/k5tls/openssl.c" do |s|
        s.sub! "    X509_EXTENSION *san_ext;", "    const X509_EXTENSION *san_ext;"
        s.sub! "    X509_NAME *name;", "    const X509_NAME *name;"
      end

      system "./configure", "--disable-nls",
                            "--disable-silent-rules",
                            "--without-system-verto",
                            *std_configure_args
      system "make"
      system "make", "install"
    end
  end

  test do
    system bin/"krb5-config", "--version"
    assert_match include.to_s, shell_output("#{bin}/krb5-config --cflags")
  end
end
