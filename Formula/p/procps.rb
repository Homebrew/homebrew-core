class Procps < Formula
  desc "Utilities for browsing procfs"
  homepage "https://gitlab.com/procps-ng/procps"
  url "https://gitlab.com/procps-ng/procps/-/archive/v4.0.8/procps-v4.0.8.tar.gz"
  sha256 "b6deed79d141033e745409e4dca20bb520952272e0bd758d8315e9245f7443e4"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.com/procps-ng/procps.git", branch: "master"

  bottle do
    manifest_sha256 "1f5cf0d325d477852bd1aa1023d752d57e9ecc7f41d62b4a01da3deb7000d12e"
    sha256 arm64_linux:  "95bb8d2cae3fc847fd8b8840ed5a019da7a2aa3d9f4085cc7a26040fa0a4491b"
    sha256 x86_64_linux: "329b9a5281dd808ee693e0da661a7699e979785356d18e64baaf8794b801814b"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on :linux
  depends_on "ncurses"

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"

    # kill and uptime are also provided by coreutils
    rm [bin/"kill", bin/"uptime", man1/"kill.1", man1/"uptime.1"]
  end

  test do
    system bin/"ps", "--version"
    assert_match "grep homebrew", shell_output("#{bin}/ps aux | grep homebrew")
  end
end
