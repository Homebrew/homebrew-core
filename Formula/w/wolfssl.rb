class Wolfssl < Formula
  desc "Embedded SSL Library written in C"
  homepage "https://www.wolfssl.com"
  # Git checkout automatically enables extra hardening flags
  # Ref: https://github.com/wolfSSL/wolfssl/blob/master/m4/ax_harden_compiler_flags.m4#L71
  url "https://github.com/wolfSSL/wolfssl.git",
      tag:      "v5.9.6-stable",
      revision: "e45c9bb894c69176b7c1b8c45aa04fbe258a3370"
  license "GPL-3.0-or-later"
  compatibility_version 3
  head "https://github.com/wolfSSL/wolfssl.git", branch: "master"

  livecheck do
    url :stable
    regex(/v?(\d+(?:\.\d+)+)[._-]stable/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3fcda2ff9246d64cb40a4ebeb82e2fa2d36435881169d60ae55eaac417a35ac5"
    sha256 cellar: :any, arm64_golden_gate: "b87b4f1750199d6a43529679be7ab308a63849ef8a77bfc3b9fd2b85ca645e04"
    sha256 cellar: :any, arm64_tahoe:       "f2c9378cec18eb6972ad790710cb7d8306f853ecb3419d62e0fe51f667ff03fb"
    sha256 cellar: :any, arm64_sequoia:     "8d1f631f5bfee27b53bcc521edc8b13f3169fdf43d443d1ea5291417d4f2546a"
    sha256 cellar: :any, arm64_linux:       "513a5d4bab6df1005cfc87f2235069fa0f5bed01a6373b93f8db54b95444cdfd"
    sha256 cellar: :any, x86_64_linux:      "1b418479bcd18fb93210d92079b19d1a8ca553d10b5ad087e0ff6f32dcad90f0"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    args = %W[
      --infodir=#{info}
      --mandir=#{man}
      --sysconfdir=#{etc}
      --disable-bump
      --disable-earlydata
      --disable-examples
      --disable-fortress
      --disable-md5
      --disable-silent-rules
      --disable-sniffer
      --disable-webserver
      --enable-all
      --enable-reproducible-build
    ]

    # https://github.com/wolfSSL/wolfssl/issues/8148
    args << "--disable-armasm" if OS.linux? && Hardware::CPU.arm?

    # Extra flag is stated as a needed for the Mac platform.
    # https://www.wolfssl.com/docs/wolfssl-manual/ch2/
    # Also, only applies if fastmath is enabled.
    ENV.append_to_cflags "-mdynamic-no-pic" if OS.mac?

    system "./autogen.sh"
    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "check"
    system "make", "install"
  end

  test do
    system bin/"wolfssl-config", "--cflags", "--libs", "--prefix"
  end
end
