class Haproxy < Formula
  desc "Reliable, high performance TCP/HTTP load balancer"
  homepage "https://www.haproxy.org/"
  url "https://www.haproxy.org/download/3.5/src/haproxy-3.5.0.tar.gz"
  sha256 "0b020ef39f9dc4eaa1e27bbb66c857666bbf0564530153fe4adf66fd62924d6c"
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url :homepage
    regex(/href=.*?haproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "25770d386d6a1f490c6fbeaeea94f290de5a64c6f72958dcbf3786b5d47556fc"
    sha256 cellar: :any, arm64_golden_gate: "f6e3f0d4a80ca0dd33ed276448868287d7b183e2847a2020c01665d52b26fcf6"
    sha256 cellar: :any, arm64_tahoe:       "effd5dd00c40d550f3efcc1e518599c95d79e9f2708e2e4c09a620ce520fcacb"
    sha256 cellar: :any, arm64_sequoia:     "1b4600ddf3a764f7e18859990397b34ad4a34f0ef9394ea36960ea704ef497fa"
    sha256 cellar: :any, arm64_linux:       "6e7305797509e52ca1a1a1f0789d9b118057e6bec42c7f0eed83b5632ecba332"
    sha256 cellar: :any, x86_64_linux:      "cd60be45a4bd3a779fa5a3a22d47d1bf7e11bd4e6c98000610f020f1605dcd37"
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
