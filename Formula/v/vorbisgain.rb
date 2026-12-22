class Vorbisgain < Formula
  desc "Add Replay Gain volume tags to Ogg Vorbis files"
  homepage "https://sjeng.org/vorbisgain.html"
  url "https://sjeng.org/ftp/vorbis/vorbisgain-0.37.tar.gz"
  sha256 "dd6db051cad972bcac25d47b4a9e40e217bb548a1f16328eddbb4e66613530ec"
  license "LGPL-2.1-only"

  livecheck do
    url "https://sjeng.org/ftp/vorbis/"
    regex(/href=.*?vorbisgain[._-]v?(\d+(?:\.\d+)+)\.(?:t|zip)/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "c9497115a9180b3fab50cf4a8a6758eae522a0c89c44c68e20aa60ccafb386a9"
    sha256 cellar: :any, arm64_golden_gate: "cbaf515353fbb3c04565819c8de643e19fb4c6396f11bfeb503bde18c7cba7a2"
    sha256 cellar: :any, arm64_tahoe:       "c6a0a399bdb0cc57a500e9a9f00388999f28f76dc9f9deb09c45c582daa4a6a8"
    sha256 cellar: :any, arm64_sequoia:     "07723567d28f53a20624d955887f706e4605c7d69ba6dff39353045b9eea4274"
    sha256 cellar: :any, arm64_linux:       "7450891729127972ec6820ef685daffb5c73f081f62b01de6f83efd7a242c2b1"
    sha256 cellar: :any, x86_64_linux:      "016ae497b0440a70fdd2e8adab01e6a9c2af6d7602f0ce53caa97ae12f177a37"
  end

  depends_on "libogg"
  depends_on "libvorbis"

  deny_network_access!

  def install
    # fix implicit-function-declaration errors
    ENV.append_to_cflags "-DGWINSZ_IN_SYS_IOCTL"
    inreplace "misc.c", "#include <string.h>", "#include <string.h>\n#include <unistd.h>"

    system "./configure", "--prefix=#{prefix}", "--mandir=#{man}"
    system "make", "install"
  end

  test do
    system bin/"vorbisgain", "--version"
  end
end
