class HaproxyAT28 < Formula
  desc "Reliable, high performance TCP/HTTP load balancer"
  homepage "https://www.haproxy.org/"
  url "https://www.haproxy.org/download/2.8/src/haproxy-2.8.35.tar.gz"
  sha256 "e3f91616e36d7e2f216379d1caddafb8716c72f086db970c3d33ea6ebeeafad9"
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url "https://www.haproxy.org/download/2.8/src/"
    regex(/haproxy[._-]v?(2\.8(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "023f9b0e9cc579e0f4ccdedd6f2c283e82d87b2dad29869f8e948559cc644ea6"
    sha256 cellar: :any, arm64_golden_gate: "4e5099c01ab4bc260d4a67e9c321254e601552f00914cbde9074d38fdc930afe"
    sha256 cellar: :any, arm64_tahoe:       "5585cc2ea9bcefc525580019a0bd1729662ea49d69996c10b6e0ff88c9446e47"
    sha256 cellar: :any, arm64_sequoia:     "67d3d4654f70a2a03a3b6c1152c436ae1ac727b846495e17511cb527fbcf9360"
    sha256 cellar: :any, arm64_linux:       "74b10b329341cc1fa889a36bcd34205b4a24319b05cfe9b57e912be8841d6b99"
    sha256 cellar: :any, x86_64_linux:      "beb0444edd2596fa456afcc674006b02239b0de5f2c22a2c992f0e327aab66db"
  end

  keg_only :versioned_formula

  # https://www.haproxy.org/
  # https://endoflife.date/haproxy
  disable! date: "2028-04-01", because: :unmaintained

  depends_on "openssl@3"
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
