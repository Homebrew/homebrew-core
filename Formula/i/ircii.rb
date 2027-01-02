class Ircii < Formula
  desc "IRC and ICB client"
  homepage "http://www.eterna23.net/ircii/"
  url "https://ircii.warped.com/ircii-20270101.tar.bz2"
  mirror "https://deb.debian.org/debian/pool/main/i/ircii/ircii_20270101.orig.tar.bz2"
  sha256 "2852e6c0665b6d1b1a4d8a7091f0e727bc730539e2e019c9a2a1ec7a81bb03bd"
  license all_of: [
    "BSD-3-Clause",
    "BSD-2-Clause",
    "GPL-2.0-or-later",
    "MIT",
    :public_domain,
  ]

  livecheck do
    url "https://ircii.warped.com/"
    regex(/href=.*?ircii[._-]v?(\d{6,8})\.t/i)
  end

  bottle do
    manifest_sha256 "f5d8846d334599aa0a7c1522769207b4bc2af91abd520a1b473a8c8112014dd3"
    sha256 arm64_golden_gate: "08aeb9071a44950c12c90c8f3a0a76dbf7386f73e9a3a1d546cc75dcfcf7bece"
    sha256 arm64_tahoe:       "99c5cfc8334d83094b1aa80dad39a006d1f05610006fe84cdcadc3c97577b874"
    sha256 arm64_sequoia:     "887e325faaa5a9ef03f764444ff982854f7c83d1e8e16891848aaa0d85c9d4b0"
    sha256 arm64_linux:       "39173d689015000dd4f5e67d33c099cca5f5b0e653c8d25ca02a17e706163016"
    sha256 x86_64_linux:      "b8b8984f815fca6ac2613eaefc726bf7efb8a6bdefce7ee8fbb18cb6193b0e92"
  end

  depends_on "openssl@4"

  uses_from_macos "libxcrypt"
  uses_from_macos "ncurses"

  deny_network_access!

  def install
    ENV.append "LIBS", "-liconv" if OS.mac?
    system "./configure", "--prefix=#{prefix}",
                          "--with-default-server=irc.libera.chat",
                          "--enable-ipv6"
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    IO.popen("#{bin}/irc -d", "r+") do |pipe|
      assert_match "Connecting to port 6667 of server irc.libera.chat", pipe.gets
      pipe.puts "/quit"
      pipe.close_write
      pipe.close
    end
  end
end
