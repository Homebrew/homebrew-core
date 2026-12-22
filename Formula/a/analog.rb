class Analog < Formula
  desc "Logfile analyzer"
  homepage "https://www.c-amie.co.uk/software/analog/"
  url "https://github.com/c-amie/analog-ce/archive/refs/tags/6.0.20.tar.gz"
  sha256 "77d9ca5c5a372fa32002a755b1b7caf58105e99ccaa4d19b447076758d284d5e"
  license "GPL-2.0-only"
  head "https://github.com/c-amie/analog-ce.git", branch: "master"

  bottle do
    manifest_sha256 "b96708af156c8755d619ca6a028f5454af47f18aed36376f3d8fad01f2964bc0"
    sha256 arm64_golden_gate: "807e0ed3bae5837a59dbd88fced3583bfcff8ea917beff59607f52b0a3a2d624"
    sha256 arm64_tahoe:       "f60f8e30ecb676bccf0bda41fa605eaae8ed2b803ed48fab328804ba9917761e"
    sha256 arm64_sequoia:     "e8fdcd4666f22c2ed4c406f4c1003a7618b7058c090d78d27463dfe7f941d47a"
    sha256 arm64_linux:       "701478b44c03f86be055e9d95009839d2b4231bcac05b3d7c2d0bfc81cd4f4f9"
    sha256 x86_64_linux:      "5d44b9f094171dae948269ce4d837786cf7c061e5d3a54d0997c1bd551ae10af"
  end

  depends_on "gd"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "minizip"
  depends_on "pcre2"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    target_os = OS.mac? ? "OSX" : "UNIX"
    args = [
      "CC=#{ENV.cc}",
      "CFLAGS=#{ENV.cflags}",
      %Q(DEFS='-DLANGDIR="#{pkgshare}/lang/"' -DHAVE_GD -DHAVE_ZLIB -DHAVE_BZLIB -DHAVE_PCRE),
      "LIBS=-lgd -lpng -ljpeg -lz -lbz2 -lpcre2-8 -lminizip -lm",
      "OS=#{target_os}",
      "SUBDIRS=libgd",
      "SUBDIROBJS=libgd/gdfontf.o",
    ]
    system "make", *args

    bin.install "analog"
    pkgshare.install "examples", "how-to", "images", "lang"
    pkgshare.install "analog.cfg-sample"
    (pkgshare/"examples").install "logfile.log"
    man1.install "analog.man" => "analog.1"
  end

  test do
    output = shell_output("#{bin}/analog #{pkgshare}/examples/logfile.log")
    assert_match "(United Kingdom)", output
  end
end
