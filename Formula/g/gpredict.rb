class Gpredict < Formula
  desc "Real-time satellite tracking/prediction application"
  homepage "https://oz9aec.dk/gpredict/"
  url "https://github.com/csete/gpredict/releases/download/v2.8/gpredict-2.8.tar.bz2"
  sha256 "8acc7b852ae537826149dc5373c2d836d216c5a524cc2f1e5e14fdc4a2d27920"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e4df56addf83bb6eb81ea7b66acb4183f96db6ab4cbc49dda8ce474dc80f22d4"
    sha256 arm64_golden_gate: "31b7fece347d401ec1c83460103309858092eb2c76f42a53dbf3f2251229a26d"
    sha256 arm64_tahoe:       "7e1d0d44d18f357b73a85a198def7df762046c016ea964f3dd8774b12e019d8f"
    sha256 arm64_sequoia:     "9b30b1d882c04bac530864f9663f891f93a27fef60aaa429f16d447f719f4b61"
    sha256 arm64_linux:       "3a6b8dfa9c21f97e1059031e3c71bda550ac6286ecbac8188265b314b5718a46"
    sha256 x86_64_linux:      "e35decae3460b0528cb927fe682ff92b23da473365d3849b3e7a0d410e8bca70"
  end

  head do
    url "https://github.com/csete/gpredict.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "gettext" => :build
  depends_on "intltool" => :build
  depends_on "pkgconf" => :build

  depends_on "adwaita-icon-theme"
  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gtk+3"
  depends_on "hamlib"
  depends_on "pango"

  uses_from_macos "perl" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "at-spi2-core"
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "perl-xml-parser" => :build
    depends_on "xorg-server" => :test
  end

  deny_network_access!

  def install
    if build.head?
      inreplace "autogen.sh", "libtoolize", "glibtoolize"
      system "./autogen.sh", *std_configure_args
    else
      system "./configure", *std_configure_args
    end
    system "make", "install"
  end

  test do
    cmd = "#{bin}/gpredict -h"
    cmd = "#{formula_opt_bin("xorg-server")}/xvfb-run #{cmd}" if OS.linux? && ENV.exclude?("DISPLAY")
    assert_match "real-time", shell_output(cmd)
  end
end
