class Screen < Formula
  desc "Terminal multiplexer with VT100/ANSI terminal emulation"
  homepage "https://www.gnu.org/software/screen/"
  url "https://ftpmirror.gnu.org/screen/screen-5.0.4.tar.gz"
  mirror "https://ftp.gnu.org/gnu/screen/screen-5.0.4.tar.gz"
  sha256 "8abd465f20e7f5e0eb506557bfdb8f9dea411667a34403aad20b6391c718aa21"
  license "GPL-3.0-or-later"
  head "https://git.savannah.gnu.org/git/screen.git", branch: "master"

  bottle do
    manifest_sha256 "8d2681f799bb31ebcba9ce6ea48f8210cece5f8fe65063b054195f46c16423cc"
    sha256 arm64_golden_gate: "265111c415ca1d3a7b313b1c241013a17d46ee04ad571fb030ea8ae21476969a"
    sha256 arm64_tahoe:       "13a8c32d6a2139247f5f0d94eb7ed00279bee19b3049cf61e1130c5dfb36a915"
    sha256 arm64_sequoia:     "6010d7398a86308e700f9aaea20b07b3aa196365453f9fa0de45a9d7f8dfb104"
    sha256 arm64_linux:       "296608965d42bbee036082d4ffd9f8091bae03c4c1521191ca697f9a0a547aaa"
    sha256 x86_64_linux:      "81c312c2c46697352e8860ef0799e0b89e4b613a7df611ff1e19c0d9652f21f5"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  uses_from_macos "libxcrypt"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    args = %W[
      --mandir=#{man}
      --infodir=#{info}
      --enable-pam
    ]

    system "./autogen.sh"

    # Exclude unrecognized options
    std_args = std_configure_args.reject { |s| s["--disable-debug"] || s["--disable-dependency-tracking"] }
    system "./configure", *args, *std_args
    system "make", "install"
  end

  test do
    system bin/"screen", "-h"
  end
end
