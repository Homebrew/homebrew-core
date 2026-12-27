class Haproxy < Formula
  desc "Reliable, high performance TCP/HTTP load balancer"
  homepage "https://www.haproxy.org/"
  url "https://www.haproxy.org/download/3.5/src/haproxy-3.5.2.tar.gz"
  sha256 "c20a9f99784f39ca0f198df0220db84ce6be2c80bed7d4cd17c5401c8992b9ea"
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url :homepage
    regex(/href=.*?haproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "eed6ae46bcf44da52f6c1e4cd5e8d74c4343da55c85a360c71b0f89908bdc420"
    sha256 cellar: :any, arm64_golden_gate: "324c11773ead0406def99021a7152f264eb7f3de9def956527c98cf3726c5fe2"
    sha256 cellar: :any, arm64_tahoe:       "bb1f7596952373d93aa4d5785dd4450a917e24e41dca08f8bf020fc7e71a5653"
    sha256 cellar: :any, arm64_sequoia:     "c8be9ef3ad174de62750838674b8eee3362b666e0ac2a44f1f20cdf1db06e5e1"
    sha256 cellar: :any, arm64_linux:       "fd74ca21148cb628e36d5d96f2b0415f71186edcb01edd656a9a16bbb9e3a41b"
    sha256 cellar: :any, x86_64_linux:      "3dcad689b7ef5c3429667ee260d258b0e7a4417dcf638ab5313566c8acc7ce56"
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
