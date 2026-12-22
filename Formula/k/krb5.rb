class Krb5 < Formula
  desc "Network authentication protocol"
  homepage "https://web.mit.edu/kerberos/"
  url "https://kerberos.org/dist/krb5/1.22/krb5-1.22.5.tar.gz"
  mirror "http://fresh-center.net/linux/misc/krb5-1.22.5.tar.gz"
  sha256 "b46a99a5e56ea8f027e9315dd0a149f37b72257d56c61d415d6293d43674f43d"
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
    manifest_sha256 "2e9ca2590f17a1038a80c959ac5a083f16a01ec1b9cdb845806e044b4fb7658c"
    sha256 arm64_golden_gate: "45cfb98bf25481e9b67c94a04d823e097fecb9c14f85d569c7c5ba2ae17189c6"
    sha256 arm64_tahoe:       "a806b967d80a91ce6b17fcd2b80c98214f1f545b1f6802568a4563af80a6fbbc"
    sha256 arm64_sequoia:     "3fb39dbbe0b81886b612c6db38fec7f8bef7c6b4dab84eb81411282d650f4af2"
    sha256 arm64_linux:       "7ca4301faaa38647cd36f865077b1b84d09e611549990c3c2cb54cb22ae9ec1d"
    sha256 x86_64_linux:      "392d9b33d45d67fb2f80368e6cb043f9e17acd0e42d5e4b40fbe29baf71a0ce6"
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
