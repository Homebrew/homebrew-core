class Xterm < Formula
  desc "Terminal emulator for the X Window System"
  homepage "https://invisible-island.net/xterm/"
  url "https://invisible-mirror.net/archives/xterm/xterm-414.tgz"
  mirror "https://deb.debian.org/debian/pool/main/x/xterm/xterm_414.orig.tar.gz"
  sha256 "1c51b31fa05e07cc4d9f18d72b1ceb5cb7bebb6575118f99e6fe2539467ad2b4"
  license all_of: ["X11", "HPND"]
  compatibility_version 1

  livecheck do
    url "https://invisible-mirror.net/archives/xterm/"
    regex(/href=.*?xterm[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "3329d826488036eba5287dd4fe0b2c921d2c60bbe15d66ec688f3a430b8f6dd0"
    sha256 arm64_golden_gate: "06bf78079c92ab37a758ca20b6a2832e00637cc8f32359757e39d126f9b758df"
    sha256 arm64_tahoe:       "65be2e6fbccb22a22337c2e49c6442828dbdd20b451290fc1b75cd2d0680131d"
    sha256 arm64_sequoia:     "d9c21e314ac3af8b376016e4c1f0288918229c390e1764928ff4c2fc4819a93e"
    sha256 arm64_linux:       "4593b3c546e4c24eef682917232cc02ea1ef85f914ae5dc2478a1513132c7ad3"
    sha256 x86_64_linux:      "254ed411e47f06e435c9928a8d66d1ebae9e3b619ed3357b7ad4d233b42ef122"
  end

  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "libice"
  depends_on "libx11"
  depends_on "libxaw"
  depends_on "libxext"
  depends_on "libxft"
  depends_on "libxinerama"
  depends_on "libxmu"
  depends_on "libxpm"
  depends_on "libxt"

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    %w[koi8rxterm resize uxterm xterm].each do |exe|
      assert_path_exists bin/exe
      assert_predicate bin/exe, :executable?
    end
  end
end
