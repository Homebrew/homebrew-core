class HaproxyAT28 < Formula
  desc "Reliable, high performance TCP/HTTP load balancer"
  homepage "https://www.haproxy.org/"
  url "https://www.haproxy.org/download/2.8/src/haproxy-2.8.34.tar.gz"
  sha256 "0fdf840a596c19484e2287bd6d9bd0b864ce27d62271270fb626098e3a423f7c"
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url "https://www.haproxy.org/download/2.8/src/"
    regex(/haproxy[._-]v?(2\.8(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "25b13fca3375cfe60209cff8429df73eba57fe635eae6e4d6804641c505f7b7c"
    sha256 cellar: :any, arm64_golden_gate: "040d7ed245a09d1ef5789f9f8de27a2d14446dcdcc712729fc59ef51bf92b182"
    sha256 cellar: :any, arm64_tahoe:       "d08e02863813d202015ad4e12d98447988d6550c31726834a45ec15dfbbaa648"
    sha256 cellar: :any, arm64_sequoia:     "aa9f39a6aa44c2c0a1913e169a25237ad7bbbc434dea3b9d06723d95a9ca18f2"
    sha256 cellar: :any, arm64_linux:       "536f1df074ca6e07e6b6742448de9d940ae10902ccaff2641ed8aa7194d26bdf"
    sha256 cellar: :any, x86_64_linux:      "168a0484307ac3b0d0ab804605922859e774be5bcb16fd8c9ed76d36d995b29b"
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
