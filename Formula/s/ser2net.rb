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
    manifest_sha256 "1205986ad12f0c45392f36109f86d7ed55bfc5f7722cd5c0a6555c5d21c147b3"
    sha256 arm64_golden_gate: "c3b95efedcf9c101ddffc109b05f32a5b85bbd668d6a1180e88aba399a3230d8"
    sha256 arm64_tahoe:       "f4331dc1a054e6945cdf36919dd833061f4db6a4090f2c5a5b6f966fc35d8d71"
    sha256 arm64_sequoia:     "3da35d2fe85a0acdc302c1d04d6739b903a05c6748815c9dd5222f986d6c32af"
    sha256 arm64_linux:       "2f6c640fcd9aa84b5b50ad3a45029e399f2a705789b7ae5d67177fff9919764e"
    sha256 x86_64_linux:      "d36cb590401e2cd1e04287a338db7af25f49ad7e48605e9e84c3b84d34e6e8fc"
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
