class Cups < Formula
  desc "Common UNIX Printing System"
  homepage "https://github.com/OpenPrinting/cups"
  # This is the author's fork of CUPS. Debian have switched to this fork:
  # https://lists.debian.org/debian-printing/2020/12/msg00006.html
  url "https://github.com/OpenPrinting/cups/releases/download/v2.4.21/cups-2.4.21-source.tar.gz"
  sha256 "7ec48cf2a818266a31f8c38cb4c986c689f7776605de83b352a55e7281bea70f"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 1
  head "https://github.com/OpenPrinting/cups.git", branch: "master"

  livecheck do
    url :stable
    regex(/^(?:release[._-])?v?(\d+(?:\.\d+)+(?:op\d*)?)$/i)
  end

  bottle do
    manifest_sha256 "11760179243ba6b53854696f364530b4e2962418ff80f0f7e62f5fbcf8fb6b37"
    sha256 arm64_golden_gate: "b78776dca9872daac6f5bae78149d3eb5b18a2d5b390729f25bd7971ede2172b"
    sha256 arm64_tahoe:       "8678a04062866cef2329b095c1798765e97ce620b01f573879025b1f2f445e04"
    sha256 arm64_sequoia:     "ee80cf7f2f0615066abd60ca0858eb0130d2b71148aa9f4c1bcafc520e5269bf"
    sha256 arm64_linux:       "81d74895adc8aed76cc02df85dbdb365aebcd39db7ba2eb0d9faeaa86fcf82cc"
    sha256 x86_64_linux:      "6ac0647a5897b41c33c183e70a4c7847dfe2aacb68c3c10aa33ace6f6e7c4fed"
  end

  keg_only :provided_by_macos

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "./configure", "--with-components=core",
                          "--with-tls=openssl",
                          *std_configure_args
    system "make", "install"
  end

  test do
    port = free_port.to_s
    with_test_process("#{bin}/ippeveprinter", "-p", port, "Homebrew Test Printer") do
      sleep 2
      assert_match("Homebrew Test Printer", shell_output("curl 127.0.0.1:#{port}"))
    end
  end
end
