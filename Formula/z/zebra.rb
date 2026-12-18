class Zebra < Formula
  desc "Information management system"
  homepage "https://www.indexdata.com/resources/software/zebra/"
  url "https://ftp.indexdata.com/pub/zebra/idzebra-2.2.12.tar.gz"
  sha256 "02d9c02c86bcdb9a79943fa4cbaa56f9f0efc37e302a4d9d14ad21d2d603db78"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://ftp.indexdata.com/pub/zebra/"
    regex(/href=.*?idzebra[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "65273a59e3a246b93cdbcfd7a4740586772fa484db6f1546eced139da4875717"
    sha256 arm64_golden_gate: "b01af875b266fdf7bddde50cd14b1438790e4d8d78c23e1d76f7d46c46e5e7a1"
    sha256 arm64_tahoe:       "a903813ecf53e540353545198d0beffd822a93709f043c3631e7242d7d38f300"
    sha256 arm64_sequoia:     "42e4403d32aed56c7fc186fecfc9e05c1b8a0940f35d343dc4111b4a642e16af"
    sha256 arm64_linux:       "05a5840456397f52717d9f1d9668637be00c5b33ff373fe7c937d21409a9919c"
    sha256 x86_64_linux:      "348306df89ee75c1730a14976814fa1274701e71e49a1d49006146e0b250da11"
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
