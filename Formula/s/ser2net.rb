class Ser2net < Formula
  desc "Allow network connections to serial ports"
  homepage "https://ser2net.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/ser2net/ser2net/ser2net-4.6.11.tar.gz"
  sha256 "0d941b70b1f52e51f0bf32c346acb211feb4bdbee9bf55001371779a16266539"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    regex(%r{url=.*?/ser2net[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "7820584588de5d0465965c6fa00b504e0890f714ad92c144c3139d78fd5dd92a"
    sha256 arm64_golden_gate: "6522f40f7f057ff6416cf295790b2292b5cab191aec53681c4de32e00a8fdad1"
    sha256 arm64_tahoe:       "b2eb742f92ea3afbb60a30329731f3c6251e6b51574d64a92cce36b37341c70d"
    sha256 arm64_sequoia:     "7cd42bc261bb1c861a4d5dc5dbc59a369d706cf74da472207d56f974459a94a7"
    sha256 arm64_linux:       "249ddd8ab637384b22ec10d95c52459bf4092609da1bac9e2f33f03e3bf8dfb1"
    sha256 x86_64_linux:      "610bb32b38896ca180dd5363aa94edd770e9558debf3b19a5d10092e45ed1f5f"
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
