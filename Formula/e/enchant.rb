class Enchant < Formula
  desc "Spellchecker wrapping library"
  homepage "https://rrthomas.github.io/enchant/"
  url "https://github.com/rrthomas/enchant/releases/download/v2.8.23/enchant-2.8.23.tar.gz"
  sha256 "aa9a4947d0eba335424ac8ea8710c233dd72de0c4c8bceaec59de2a12389e7fc"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "c72f284fce27f905e38820f9fa7bd5784e446281fcad671c14c5fccf95d11242"
    sha256 arm64_golden_gate: "d92daef7f9274ce0adee895a9c7720026fe1d518ce4a5969f873ad64e568f56a"
    sha256 arm64_tahoe:       "d7291be0657b5d829b01faf372bde315d0bf53be148f605d3b991ee00cc5e9d6"
    sha256 arm64_sequoia:     "50460134e00ee621bc6b204b21d6a93990d9490369ae792fc72b154a0984cb67"
    sha256 arm64_linux:       "c24e0c0f32cd6d75672de2b4e37293977eb3396fe47ce1d1bde296314f615cdb"
    sha256 x86_64_linux:      "46bbd293ae398a080ca477932c42baf09f026dfe969db855b037b59c81d22ebf"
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
