class Xterm < Formula
  desc "Terminal emulator for the X Window System"
  homepage "https://invisible-island.net/xterm/"
  url "https://invisible-mirror.net/archives/xterm/xterm-413.tgz"
  mirror "https://deb.debian.org/debian/pool/main/x/xterm/xterm_413.orig.tar.gz"
  sha256 "c7f6b6dd9aeab68e8cf23f152b10a39d36629c8e81b501703980242644de086e"
  license all_of: ["X11", "HPND"]
  compatibility_version 1

  livecheck do
    url "https://invisible-mirror.net/archives/xterm/"
    regex(/href=.*?xterm[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "ce2e2ae6a23ed9b47c65f2d2721b7089fa47da7c67d7aecb914807f24db43230"
    sha256 arm64_golden_gate: "944b10b64d04e397f768d744be7efb1639133eda23232db83b8271bb5e585cfd"
    sha256 arm64_tahoe:       "eeb25b33dd6d7466095d9cc3b58fe8215f8b50abe9ad219d650be0a956c58157"
    sha256 arm64_sequoia:     "8cd383e0b19e53a311f7855ff8abc060f2a7dfc06f8bbb39c26982cabcf3a778"
    sha256 arm64_linux:       "d95bb63d38d86e899098ce62e53685979c28fab6201b0ac79a5554933d0c1866"
    sha256 x86_64_linux:      "d879838031d2c149358d231bafed75e4ece073f4d7170612c8dd4a12c7d0956c"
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
