class GtkVnc < Formula
  desc "VNC viewer widget for GTK"
  homepage "https://gitlab.gnome.org/GNOME/gtk-vnc"
  url "https://download.gnome.org/sources/gtk-vnc/1.6/gtk-vnc-1.6.1.tar.xz"
  sha256 "a9ebc78e6d662c71ace0acb950b0bfa096e2d37427f7d7f81aac2d2ce96f8da4"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  # gtk-vnc doesn't use the usual "even-numbered minor is stable" GNOME version
  # scheme, so we have to provide a regex to opt out of the `Gnome` strategy's
  # version filtering (for now).
  livecheck do
    url :stable
    regex(/gtk-vnc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "bfd89ecfcc411345b4c6dce386138b21fa43aa9105712c052f071851cb66f88a"
    sha256 arm64_golden_gate: "4b4df51fac7eae62336257db629cc6dfdb9ce4f51cb94ed6c2e1b42d692c9dac"
    sha256 arm64_tahoe:       "6d5346ea3d15f7a8d8c677292d69132ba96e58a172a6a98a07b8e217482a8561"
    sha256 arm64_sequoia:     "9da955e38b5cf96cd1b66b45544d3b8d2c7b6381c2cf25704e8321671560adbb"
    sha256 arm64_linux:       "467329075f3c9ddb11f337454e37abfccfa4fe9465b59978dc001997132f5333"
    sha256 x86_64_linux:      "6f5c149a92f727d12793a700db779d5d3dcca0f4a63c5d280c582462710f0bf8"
  end

  depends_on "gettext" => :build
  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gmp"
  depends_on "gnutls"
  depends_on "gtk+3"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "libx11"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dwith-vala=disabled", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system bin/"gvnccapture", "--help"
  end
end
