class Enchant < Formula
  desc "Spellchecker wrapping library"
  homepage "https://rrthomas.github.io/enchant/"
  url "https://github.com/rrthomas/enchant/releases/download/v2.8.22/enchant-2.8.22.tar.gz"
  sha256 "f3e79415f72d9a164093fda774f38744549ce7ce8203e644e3034d858204b32d"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "82b5ec6a411e57409ccf680050ec25acb7af601cc172340729a2d7ce9d4c56cd"
    sha256 arm64_golden_gate: "d9a7e9bcbc44a6acf80a485d7682644e6d53af96845085ee1ae56eec0c6a19ca"
    sha256 arm64_tahoe:       "cba90969ccb5916ed09d2965ffaf421c8a2fdbe8cfb270457696a7dbf34d3947"
    sha256 arm64_sequoia:     "fa38def77500668291ad3fe9d5f5c064460029e35efd927b6583a98c406cc094"
    sha256 arm64_linux:       "72cc8bc21a46780ada5b8bdcf1622de0b7021e4850f80c62ec789a425cfddd32"
    sha256 x86_64_linux:      "fa3a316739f159da30e124400277851db5e2b8585049234da460b72a9705baa8"
  end

  depends_on "pkgconf" => :build
  depends_on "aspell"
  depends_on "glib"

  uses_from_macos "mandoc" => :build

  on_macos do
    depends_on "gettext"
  end

  on_system :linux, macos: :ventura_or_newer do
    depends_on "groff" => :build
  end

  deny_network_access!

  def install
    # mandoc is only available since Ventura, but groff is available for older macOS
    inreplace "src/Makefile.in", "groff ", "mandoc " if !OS.mac? || MacOS.version >= :ventura

    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--enable-relocatable"

    system "make", "install"
    ln_s "enchant-2.pc", lib/"pkgconfig/enchant.pc"
  end

  test do
    text = "Teh quikc brwon fox iumpz ovr teh lAzy d0g"
    enchant_result = text.sub("fox ", "").split.join("\n")
    file = "test.txt"
    (testpath/file).write text

    # Explicitly set locale so that the correct dictionary can be found
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_equal enchant_result, shell_output("#{bin}/enchant-2 -l #{file}").chomp
  end
end
