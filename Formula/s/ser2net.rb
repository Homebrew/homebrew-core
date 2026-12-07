class Ser2net < Formula
  desc "Allow network connections to serial ports"
  homepage "https://ser2net.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/ser2net/ser2net/ser2net-4.6.10.tar.gz"
  sha256 "b6b6128be60a789900d6918c32dcad422a3f111b15cd6d268873991e4e3d131a"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    regex(%r{url=.*?/ser2net[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "dbaec6d07417a577d629a534debc90c7b2ccb1f4c706d5229e5df621ddefcc00"
    sha256 arm64_golden_gate: "48f60b6b808e8e770d11131221954c7a6197b766e91408719ea686406f36d4fb"
    sha256 arm64_tahoe:       "f5b9233f0165176d998d68304a7f2425d3c2d1c326cd2894f69e9aee2a8fee6a"
    sha256 arm64_sequoia:     "a028f6f6b524d4b273d2e4065cd164768dccbaf64bfbad97cdb99e8a5977853c"
    sha256 arm64_linux:       "a2b21a3261f4128b4dc776485b156d698627871914d2b88f0aa01e363ee09560"
    sha256 x86_64_linux:      "ffa23bcdc51a27da4a86d8bc4d38a02cd9787300c4f0a9784e1d64108a4a4d70"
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
