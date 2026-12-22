class Haproxy < Formula
  desc "Reliable, high performance TCP/HTTP load balancer"
  homepage "https://www.haproxy.org/"
  url "https://www.haproxy.org/download/3.5/src/haproxy-3.5.1.tar.gz"
  sha256 "a3913d802e364dfe6be7d4ccea4b52960167b5a7060933a262b904b39242ec9f"
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url :homepage
    regex(/href=.*?haproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f683d1a6562dece3d5a3ab1627011e577429e82d0db63b717bcabe2e04602e2a"
    sha256 cellar: :any, arm64_golden_gate: "688bf7d3d4c026a547bcd9bff8837054a50fec4af1979119f3c7c8e7bcbe5fda"
    sha256 cellar: :any, arm64_tahoe:       "1c287db80de147b5d0b2df78e0c977b420356126e6401fb7b645345ac500b0c4"
    sha256 cellar: :any, arm64_sequoia:     "cbda34dfb54b746a23e1b25f772f9c6c9455263c2a25e6812427959f283432a4"
    sha256 cellar: :any, arm64_linux:       "1e5d8bfbb0ea4f702fd6656514c8f8e5471f94ffb5b4eb009a2d219d2db48762"
    sha256 cellar: :any, x86_64_linux:      "d27944d483b43376f8c4d327ff70897dd3e767a280af1733c6d0dbabac27ae78"
  end

  depends_on "openssl@4"
  depends_on "pcre2"

  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      USE_PCRE2=1
      USE_PCRE2_JIT=1
      USE_OPENSSL=1
      USE_PROMEX=1
      USE_QUIC=1
      USE_ZLIB=1
    ]

    target = if OS.mac?
      "osx"
    else
      "linux-glibc"
    end
    args << "TARGET=#{target}"

    # We build generic since the Makefile.osx doesn't appear to work
    system "make", *args
    man1.install "doc/haproxy.1"
    bin.install "haproxy"
  end

  service do
    run [opt_bin/"haproxy", "-f", etc/"haproxy.cfg"]
    keep_alive true
    log_path var/"log/haproxy.log"
    error_log_path var/"log/haproxy.log"
  end

  test do
    system bin/"haproxy", "-v"
  end
end
