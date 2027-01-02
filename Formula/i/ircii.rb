class Ircii < Formula
  desc "IRC and ICB client"
  homepage "http://www.eterna23.net/ircii/"
  url "https://ircii.warped.com/ircii-20261231.tar.bz2"
  mirror "https://deb.debian.org/debian/pool/main/i/ircii/ircii_20261231.orig.tar.bz2"
  sha256 "cc62e234da60deac974fae3a40ab33c5c7c411b7bba8782613f87a02fbf15c94"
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
    manifest_sha256 "ecc1729692937cb9f91722cda5dff5253d14ca62e1ba3b97733d6b45e0374cd0"
    sha256 arm64_golden_gate: "5e3b082a94a6e48bbe75b729d69b5678849a5e2071f21d76709ad147d36c996b"
    sha256 arm64_tahoe:       "e60f77e316e74c39e712f7d9bf5a9af1108437bfb334291e74a6f1ff583ceb99"
    sha256 arm64_sequoia:     "dcda180b6c4061bef8492c1371d9f29de33706677677d936d6f33e095c3bfbda"
    sha256 arm64_linux:       "ef26cff65c1e3cf3932cb19560bc3170a94f8da9e916c8a78f7e5b5f2cee96f2"
    sha256 x86_64_linux:      "11f3480d0832e73563eeb8039884ffba545466a622a8944f97f3ea9035e14e8d"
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
