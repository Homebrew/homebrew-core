class Nfdump < Formula
  desc "Tools to collect and process netflow data on the command-line"
  homepage "https://github.com/phaag/nfdump"
  url "https://github.com/phaag/nfdump/archive/refs/tags/v1.7.11.tar.gz"
  sha256 "38bb51aa94b5c92025746757d80613386f0143237230297e744f85db7b1adbdc"
  license "BSD-3-Clause"
  head "https://github.com/phaag/nfdump.git", branch: "master"

  bottle do
    manifest_sha256 "fe40221209b9e0f4d1c73c141545208ab413075fdde36a8af01c1f5b05fbe17b"
    sha256 cellar: :any, arm64_golden_gate: "adabc18bc19d207285a486474c7a909335e1c6afab65fa5c7adee26cc3c441c8"
    sha256 cellar: :any, arm64_tahoe:       "b1744a35d8d69617fb3b0aa21df8c2e85a088d293b239a3ebac45a92f7085728"
    sha256 cellar: :any, arm64_sequoia:     "f83a9e6bcadc5eb905d60bbc8eb2867832ab1ccb4c95aa4ba57049e719652820"
    sha256 cellar: :any, arm64_linux:       "2bc81367a4db7f01ea8f601912f48bf33bea56478feda13aa438993c2278c44c"
    sha256 cellar: :any, x86_64_linux:      "a620816243e003fa6c561efc5549d209cb6ffb30d014d0b289ef8708fbe312fe"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "bzip2"
  uses_from_macos "libpcap"

  on_linux do
    depends_on "libbsd"
  end

  allow_network_access! :test

  def install
    # FIXME: the macOS 27 SDK `fts.h` includes `<fts_compat.h>`, which resolves to the bundled
    # `src/libnffile/fts_compat.h` instead, so build the bundled fts implementation there
    ENV["ac_cv_header_fts_h"] = "no" if OS.mac? && MacOS.version >= :golden_gate

    system "./autogen.sh"
    system "./configure", "--enable-readpcap", "LEXLIB=", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"nfdump", "-Z", "host 8.8.8.8"
  end
end
