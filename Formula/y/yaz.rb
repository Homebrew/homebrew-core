class Yaz < Formula
  desc "Toolkit for Z39.50/SRW/SRU clients/servers"
  homepage "https://www.indexdata.com/resources/software/yaz/"
  url "https://ftp.indexdata.com/pub/yaz/yaz-5.39.1.tar.gz"
  sha256 "f6d4a426caa02bb35a4fc5ecda3890f9d1fc70c58dc777446ef2353387fe49e4"
  license "BSD-3-Clause"
  compatibility_version 1

  # The latest version text is currently omitted from the homepage for this
  # software, so we have to check the related directory listing page.
  livecheck do
    url "https://ftp.indexdata.com/pub/yaz/"
    regex(/href=.*?yaz[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a2f343e3941a5563431215cff829c3fd0164c8a763630fc3ce669e6c5f693445"
    sha256 cellar: :any, arm64_golden_gate: "cc63cbd8d0d094263830638ee64c3880b81ae8f7afcf5c9f0da72604bc1b0c32"
    sha256 cellar: :any, arm64_tahoe:       "e7eaa0e86a30c93671baca143b1e505eaffced11bca0b8ccfa0b7cca3efadab9"
    sha256 cellar: :any, arm64_sequoia:     "c72880766c37f573775b5099caf93626444e878f1ebb6cdbb29803877e619525"
    sha256 cellar: :any, arm64_linux:       "5b41ba41e712f697943b46a3957fec1d0885701c0503ffb87ef34a128ecb6ec9"
    sha256 cellar: :any, x86_64_linux:      "ff5f5ab77d945653cef548f6fad1210a2967c87475d876ff19baa18a39cfe8a8"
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
