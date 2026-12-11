class DnscryptWrapper < Formula
  desc "Server-side proxy that adds dnscrypt support to name resolvers"
  homepage "https://cofyc.github.io/dnscrypt-wrapper/"
  url "https://github.com/cofyc/dnscrypt-wrapper/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "911856dc4e211f906ca798fcf84f5b62be7fdbf73c53e5715ce18d553814ac86"
  license "ISC"
  revision 2
  head "https://github.com/Cofyc/dnscrypt-wrapper.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "28ec2b385a183bef8d963dd640f2e42afa0f0e98903ae51e87dc02af57612ce0"
    sha256 cellar: :any, arm64_golden_gate: "f15cd0347a1e3fedb16e8229748d5fe9e5f13dc47b9a341ae85197fdd10eed91"
    sha256 cellar: :any, arm64_tahoe:       "f4e58edbef34a5468a6d047218b5f4adf9f6e774b7713f12394e1183d579d7d8"
    sha256 cellar: :any, arm64_sequoia:     "defccac6e9ed1824faa1656cd0f3572fccec88f1438a423171e0288912ad6d6e"
    sha256 cellar: :any, arm64_linux:       "1bcdb1e43541c48b5d0e42233b6843bee5c70a2bed556d12fe94e50654dfa924"
    sha256 cellar: :any, x86_64_linux:      "4cdfd453c7222ca83e7c6e31a506c0151a90695e5bdf4ee8dc3b4b27f15c1e0c"
  end

  depends_on "autoconf" => :build
  depends_on "libevent"
  depends_on "libsodium"

  allow_network_access! :test

  def install
    # Workaround for arm64 macOS, https://github.com/cofyc/dnscrypt-wrapper/issues/177
    inreplace "compat.h", "#define HAVE_BACKTRACE 1", "" if OS.mac? && Hardware::CPU.arm?

    system "make", "configure"
    system "./configure", "--prefix=#{prefix}"
    system "make"
    system "make", "install"
  end

  test do
    system sbin/"dnscrypt-wrapper", "--gen-provider-keypair",
                                    "--provider-name=2.dnscrypt-cert.example.com",
                                    "--ext-address=192.168.1.1"
    system sbin/"dnscrypt-wrapper", "--gen-crypt-keypair"
  end
end
