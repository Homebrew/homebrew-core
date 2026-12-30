class Yaz < Formula
  desc "Toolkit for Z39.50/SRW/SRU clients/servers"
  homepage "https://www.indexdata.com/resources/software/yaz/"
  url "https://ftp.indexdata.com/pub/yaz/yaz-5.39.2.tar.gz"
  sha256 "8a34e70fafe0becec2e8de83e2f14178a97e18b366239bd3f052029d15569735"
  license "BSD-3-Clause"
  compatibility_version 1

  # The latest version text is currently omitted from the homepage for this
  # software, so we have to check the related directory listing page.
  livecheck do
    url "https://ftp.indexdata.com/pub/yaz/"
    regex(/href=.*?yaz[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ae56b843051782c735491f5bba39efdb443ceb4f3452d5367922556595ae85c7"
    sha256 cellar: :any, arm64_golden_gate: "ff9d15248263ea9363c20a5edd46c9ee236c77dc52b8c9db8686bc3c822e5567"
    sha256 cellar: :any, arm64_tahoe:       "2415061347b6733a1fadc013c22607ba32f8252908c5ddc425813e8ad379e350"
    sha256 cellar: :any, arm64_sequoia:     "4a53ff773cd0e90039dc3405e4fffc983676357969b1f7d0f2904bc5bd23c7a6"
    sha256 cellar: :any, arm64_linux:       "87c26b397703ce342b9b006502fc8f65bd7a34a4566c19c4ca9de9a54ea19d7a"
    sha256 cellar: :any, x86_64_linux:      "04b3f31be06d01b649f74b65aed57ffb78f42a3441cc5f0a7f14a7db7427025a"
  end

  head do
    url "https://github.com/indexdata/yaz.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "bison" => :build
    depends_on "docbook-xsl" => :build
    depends_on "libtool" => :build
    depends_on "tcl-tk" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "snowball" => :build
  depends_on "gnutls"
  depends_on "icu4c@79"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "readline"
  end

  deny_network_access!

  def install
    if build.head?
      ENV["XML_CATALOG_FILES"] = etc/"xml/catalog"
      system "./buildconf.sh"
    end
    icu4c_prefix = dep("icu4c").opt_prefix
    system "./configure", "--with-gnutls",
                          "--with-icu=#{icu4c_prefix}",
                          "--with-xml2",
                          "--with-xslt",
                          *std_configure_args
    system "make", "install"

    inreplace [bin/"yaz-config", *lib.glob("pkgconfig/yaz*.pc")], prefix, opt_prefix
  end

  test do
    # This test converts between MARC8, an obscure mostly-obsolete library
    # text encoding supported by yaz-iconv, and UTF8.
    marc8file = testpath/"marc8.txt"
    marc8file.write "$1!0-!L,i$3i$si$Ki$Ai$O!+=(B"
    result = shell_output("#{bin}/yaz-iconv -f marc8 -t utf8 #{marc8file}")
    result.force_encoding(Encoding::UTF_8) if result.respond_to?(:force_encoding)
    assert_equal "世界こんにちは！", result

    # Test ICU support by running yaz-icu with the example icu_chain
    # from its man page.
    configfile = testpath/"icu-chain.xml"
    configfile.write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <icu_chain locale="en">
        <transform rule="[:Control:] Any-Remove"/>
        <tokenize rule="w"/>
        <transform rule="[[:WhiteSpace:][:Punctuation:]] Remove"/>
        <transliterate rule="xy > z;"/>
        <display/>
        <casemap rule="l"/>
      </icu_chain>
    XML

    inputfile = testpath/"icu-test.txt"
    inputfile.write "yaz-ICU	xy!"

    expectedresult = <<~EOS
      1 1 'yaz' 'yaz'
      2 1 '' ''
      3 1 'icuz' 'ICUz'
      4 1 '' ''
    EOS

    result = shell_output("#{bin}/yaz-icu -c #{configfile} #{inputfile}")
    assert_equal expectedresult, result
  end
end
