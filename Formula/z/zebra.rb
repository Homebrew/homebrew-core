class Zebra < Formula
  desc "Information management system"
  homepage "https://www.indexdata.com/resources/software/zebra/"
  url "https://ftp.indexdata.com/pub/zebra/idzebra-2.2.13.tar.gz"
  sha256 "6d2e98fbaeaf0fd6e4a41f51f80855d56fcb78c54d3434e0bf64ae6c88eae9d9"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://ftp.indexdata.com/pub/zebra/"
    regex(/href=.*?idzebra[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f2fd03283077b5aed93bc0a827978e9b276120c0a9331672fbc5e33ad0259917"
    sha256 arm64_golden_gate: "78bc632a5509cf5d90faf1d473edf36da637f603adc644118db444b1b8350c60"
    sha256 arm64_tahoe:       "9c521418ed90e07b3ab233d80f69ad34af645c509301ca2f3ecfa7a07ca61492"
    sha256 arm64_sequoia:     "122389071fa439770b6aec842727622f64ef6f4850774769924276111df2cdce"
    sha256 arm64_linux:       "1c11da24d603f6a48d68aa88e9cb46c332458ad65cde71e44895a11d71733851"
    sha256 x86_64_linux:      "6c7a1b874cdb5c6a7449b4bab4c31491d207ed9c55d9483840a8ba55568fdaab"
  end

  depends_on "pkgconf" => :build
  depends_on "snowball" => :build

  depends_on "icu4c@79"
  depends_on "yaz"

  uses_from_macos "bzip2"
  uses_from_macos "expat"
  uses_from_macos "libxcrypt"
  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--enable-mod-text",
                          "--enable-mod-grs-regx",
                          "--enable-mod-grs-marc",
                          "--enable-mod-grs-xml",
                          "--enable-mod-dom",
                          "--enable-mod-alvis",
                          "--enable-mod-safari",
                          *std_configure_args
    system "make", "install"
  end

  test do
    cd share/"idzebra-2.0-examples/oai-pmh/" do
      system bin/"zebraidx-2.0", "-c", "conf/zebra.cfg", "init"
      system bin/"zebraidx-2.0", "-c", "conf/zebra.cfg", "commit"
    end
  end
end
