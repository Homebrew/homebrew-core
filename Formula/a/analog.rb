class Analog < Formula
  desc "Logfile analyzer"
  homepage "https://www.c-amie.co.uk/software/analog/"
  url "https://github.com/c-amie/analog-ce/archive/refs/tags/6.0.19.tar.gz"
  sha256 "7b5041cdf2edaa3b69e5a83d3d39bbf0234adac5324c054310d9bb9e55e3e8b3"
  license "GPL-2.0-only"
  head "https://github.com/c-amie/analog-ce.git", branch: "master"

  bottle do
    manifest_sha256 "e58d9a056b754500df8feceff1d54e6d20fa0945a6b3145e56edd08026b32f56"
    sha256 arm64_golden_gate: "0e34be496a5548a072a34d6ee97faede5877d9826f23693aa0d850e777d587e1"
    sha256 arm64_tahoe:       "c038562fce75d7d2c19ce355594854afe45a20ec9430b93044cc26b3c7d8229d"
    sha256 arm64_sequoia:     "e8b260855ac7ddbb7198dbb9b2b28301380cf2400cd6b8b614aa54c23b714cae"
    sha256 arm64_linux:       "6b0581a0bd3fe790f8b39226b67d9c5b258f70bcd26e12d2cbb07709a70f98f9"
    sha256 x86_64_linux:      "8fa29d02f874f8f02258a68757d6a5cf49d2dbaf0e8b421ffff4a223e1d35fec"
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
