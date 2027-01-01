class Ser2net < Formula
  desc "Allow network connections to serial ports"
  homepage "https://ser2net.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/ser2net/ser2net/ser2net-4.6.12.tar.gz"
  sha256 "b2189735f08c453af5ac8aff809b6b81f098c1d0d2587cbe5005b584acb271ed"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    regex(%r{url=.*?/ser2net[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "e328a2b1631588454e0a2e027b0f95cffe8e9fa7e10e9292d22f5040d963c952"
    sha256 arm64_golden_gate: "0a6e1ddeabc91b5375b139992f280019b9c6fdf10b7cf75f02b32ee10f29b268"
    sha256 arm64_tahoe:       "11f75d982ee590f0d8613c30dd7d08fc395e95d81172e0bc7c669b51c801148f"
    sha256 arm64_sequoia:     "15b62ea6e280921631a6807caef082259dc15d3d2e6b6d33b0fd715aaa4b26f9"
    sha256 arm64_linux:       "4cbd6477771d7547cd3fdce0ecebc9543503f99d5f6d5b4785e9c9262bc4f62c"
    sha256 x86_64_linux:      "e2a3272c413bd04f58de2f13c6cefdab47f5f762750bca932d0c3e999d0a01db"
  end

  depends_on "gensio"
  depends_on "libxcrypt" # for `crypt_r`
  depends_on "libyaml"

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    system "./configure", "--sysconfdir=#{etc}",
                          "--datarootdir=#{HOMEBREW_PREFIX}/share",
                          "--mandir=#{man}",
                          *std_configure_args
    system "make", "install"

    (etc/"ser2net").install "ser2net.yaml"
  end

  def caveats
    <<~EOS
      To configure ser2net, edit the example configuration in #{etc}/ser2net/ser2net.yaml
    EOS
  end

  service do
    run [opt_sbin/"ser2net", "-n"]
    keep_alive true
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{sbin}/ser2net -v")
  end
end
