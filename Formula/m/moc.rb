class Moc < Formula
  desc "Terminal-based music player"
  homepage "https://moc.daper.net/"
  license "GPL-2.0-or-later"
  revision 10

  stable do
    url "https://ftp.daper.net/pub/soft/moc/stable/moc-2.5.2.tar.bz2"
    sha256 "f3a68115602a4788b7cfa9bbe9397a9d5e24c68cb61a57695d1c2c3ecf49db08"

    # Remove for > 2.5.2; FFmpeg 4.0 compatibility
    # 01 to 05 below are backported from patches provided 26 Apr 2018 by
    # upstream's John Fitzgerald
    patch do
      file "Patches/moc/01-codec-2.5.2.patch"
    end

    patch do
      file "Patches/moc/02-codecpar-2.5.2.patch"
    end

    patch do
      file "Patches/moc/03-defines-2.5.2.patch"
    end

    patch do
      file "Patches/moc/04-lockmgr-2.5.2.patch"
    end

    patch do
      file "Patches/moc/05-audio4-2.5.2.patch"
    end
  end

  livecheck do
    url "https://moc.daper.net/download"
    regex(/href=.*?moc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c2cbcb4ebbc18a6e0575bd603c3a0c742923da66d0cf1e8736dcbff6529a8983"
    sha256 arm64_golden_gate: "6f1bf217e7e316c2d5f70fe684066aa0c488e870129245387b209d5dbaae2780"
    sha256 arm64_tahoe:       "bac52905e18eff309f2c6ba4077a3008f1ca2f449055406f511767d881b3545a"
    sha256 arm64_sequoia:     "0c9fa6831440aa41b25064c9f2d93e9827f0d4f1ea0f2e1184def14041366d1b"
    sha256 arm64_sonoma:      "f9698a87a21e1695cfc81523056a86d2a08b3ecb013b978c46b0584a2cff566e"
    sha256 arm64_ventura:     "5494731a8b584382705cf06e159d10c42fd869150ab605cf4a096b2112e61d65"
    sha256 sonoma:            "4c15f75d82b37a05b79efddabd6e670076d94570d4e25a0e72a17cf72ed82d1c"
    sha256 ventura:           "f8def0f81c78bf06d1add5d086418a0522cd207cdb3ee177d5aad5b2f3ef0c26"
    sha256 arm64_linux:       "9a554bdfd055b86a978fff7d54467fcf43261c4e88c149a5f3e81bb736447074"
    sha256 x86_64_linux:      "a62b0dee94dd77f8368039d0e86b76282df94055c16cca501dcdd8ae719251f6"
  end

  head do
    url "svn://daper.net/moc/trunk"

    depends_on "popt"
  end

  # Last release on 2016-11-16 and needs patches to build.
  # Also removed from Alpine 3.23+ and Arch Linux.
  deprecate! date: "2026-08-03", because: :unmaintained
  disable! date: "2027-02-03", because: :unmaintained

  # Remove autoconf, automake and gettext for > 2.5.2
  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "berkeley-db@5"
  depends_on "ffmpeg@4" # FFmpeg 5 issue: https://moc.daper.net/node/3644
  depends_on "flac"
  depends_on "jack"
  depends_on "libmodplug"
  depends_on "libogg"
  depends_on "libsamplerate"
  depends_on "libsndfile"
  depends_on "libtool"
  depends_on "libvorbis"
  depends_on "ncurses"
  depends_on "speex"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def install
    # macOS iconv implementation is slightly broken since Sonoma.
    # upstream bug report: https://savannah.gnu.org/bugs/index.php?66541
    ENV["am_cv_func_iconv_works"] = "yes" if OS.mac? && MacOS.version >= :sequoia

    ENV.append_path "ACLOCAL_PATH", Formula["gettext"].pkgshare/"m4"

    # Not needed for > 2.5.2
    odie "Remove `autoreconf` and dependencies!" if build.stable? && version > "2.5.2"
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *std_configure_args
    system "make", "install"
  end

  def caveats
    "You must start the jack daemon prior to running mocp."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mocp --version")
  end
end
