class Yaz < Formula
  desc "Toolkit for Z39.50/SRW/SRU clients/servers"
  homepage "https://www.indexdata.com/resources/software/yaz/"
  url "https://ftp.indexdata.com/pub/yaz/yaz-5.39.0.tar.gz"
  sha256 "d87cc0e44d1bdbecc7c21105cc566a8477655a5eeeff79cbf58302c2d8c9426f"
  license "BSD-3-Clause"
  compatibility_version 1

  # The latest version text is currently omitted from the homepage for this
  # software, so we have to check the related directory listing page.
  livecheck do
    url "https://ftp.indexdata.com/pub/yaz/"
    regex(/href=.*?yaz[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "090127045b6163e6c247abb49f7f4e3515c849b9404bb1c10034dbf5e224e5a8"
    sha256 cellar: :any, arm64_golden_gate: "fb95776d4e01e4756e48e892198bbd8d6f0bf3eda8c5e53e25ea00ade86aca87"
    sha256 cellar: :any, arm64_tahoe:       "611097195f6d9da4069f7ce20267147d24b13d031d3de2db8ce4f7b66199531c"
    sha256 cellar: :any, arm64_sequoia:     "a74ab5a73c9bd3020407948bf04401244e7d4262d7db1a6655a07cface67f954"
    sha256 cellar: :any, arm64_linux:       "639cb8fa41c713ff8fbc75c29f9345c2d20927fafb0704a169abbafb8100e3d7"
    sha256 cellar: :any, x86_64_linux:      "90e952b1ec471e1cb15ad9263994bc6cc62225833b356217b4db90927feb5dfd"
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
    depends_on "readline" # Possible opportunistic linkage. TODO: Check if this can be removed.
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
