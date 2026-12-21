class Ddcutil < Formula
  desc "Control monitor settings using DDC/CI and USB"
  homepage "https://www.ddcutil.com"
  url "https://www.ddcutil.com/tarballs/ddcutil-3.0.3.tar.gz"
  sha256 "4538f240a162a997a5f09b2bf5be8e2fc4a796533d70b7578df47f86b779a1b2"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.ddcutil.com/releases/"
    regex(/href=.*?ddcutil[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9c94aa12f2722e8914dcfdcfd1c9a6717538c680240ac074133511d566241438"
    sha256 cellar: :any, arm64_linux:  "c16abe9c81bbf776b0b334e0b11375a2d9d2e2a1f8e08846a870491ccdc4bfb2"
    sha256 cellar: :any, x86_64_linux: "d40b92628badfb80256aa3091cf9e0533ad5663f0d93da10139c754117f8431d"
  end

  depends_on "pkgconf" => :build
  depends_on "acl"
  depends_on "dbus"
  depends_on "glib"
  depends_on "i2c-tools"
  depends_on "jansson"
  depends_on "kmod"
  depends_on "libdrm"
  depends_on "libusb"
  depends_on "libx11"
  depends_on "libxext"
  depends_on "libxrandr"
  depends_on :linux
  depends_on "systemd"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_match "The following tests probe the runtime environment using multiple overlapping methods.",
      shell_output("#{bin}/ddcutil environment")
  end
end
