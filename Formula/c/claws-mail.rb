class ClawsMail < Formula
  desc "User-friendly, lightweight, and fast email client"
  homepage "https://www.claws-mail.org/"
  url "https://www.claws-mail.org/releases/claws-mail-4.4.1.tar.gz"
  sha256 "097d568cdd6e6cb52ae6f3efa3ca173b36c4b013c1af0c9fd89de179689c9d77"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://www.claws-mail.org/releases.php"
    regex(/href=.*?claws-mail[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "b55eb45b9ff58a381140a29590faf70ea0b9e24b9e6d21ac42c44a3981d3ea84"
    sha256 arm64_golden_gate: "4737fe3f49881a80ab6575bf03b3ae94126d3cb7249dfab50e920a2f6ba95839"
    sha256 arm64_tahoe:       "6ec75e14ebf678e5544adb5c5658a9ef4aed6935f393a5e5f0f6daf2c91119bb"
    sha256 arm64_sequoia:     "fc66ea1311c5e06e09e78bb59621f0c17cbd89beb00771e09c2ff19383a3f2d9"
    sha256 arm64_linux:       "1082447477ce5d2f098b510f301b7d9764b9ae56fc0d36b7c0ac05cc3d830cee"
    sha256 x86_64_linux:      "c4e7f10aee90ddf6e81919d03573393373f703412442fe835c6e7cf6100c9441"
  end

  depends_on "pkgconf" => :build
  depends_on "adwaita-icon-theme" => :no_linkage
  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gnutls"
  depends_on "gtk+3"
  depends_on "libetpan"
  depends_on "librsvg"
  depends_on "nettle"
  depends_on "pango"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "libice"
    depends_on "libsm"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Reduce overlinking
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    system "./configure", "--disable-silent-rules",
                          "--disable-archive-plugin",
                          "--disable-dillo-plugin",
                          "--disable-notification-plugin",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_equal ".claws-mail", shell_output("#{bin}/claws-mail --config-dir").strip
  end
end
