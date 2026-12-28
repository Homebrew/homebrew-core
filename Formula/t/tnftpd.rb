class Tnftpd < Formula
  desc "NetBSD's FTP server"
  homepage "https://cdn.netbsd.org/pub/NetBSD/misc/tnftp/"
  url "https://cdn.netbsd.org/pub/NetBSD/misc/tnftp/tnftpd-20231001.tar.gz"
  mirror "https://www.mirrorservice.org/sites/ftp.netbsd.org/pub/NetBSD/misc/tnftp/tnftpd-20231001.tar.gz"
  sha256 "24a51bd2e5818ddb8c2479df9c8175a78dd8a5ef49ee3ab09f5f39c35069826e"
  license all_of: ["BSD-2-Clause", "BSD-3-Clause", "ISC"]
  revision 1

  livecheck do
    url :homepage
    regex(/href=.*?tnftpd[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "c4b4dc26cee15585dd6bb1f76c58e43adeabee96aa6dfdccdac0efc4209755a4"
    sha256 arm64_golden_gate: "7e9fdccc03c4d7d5261452b9403df0bc07389497da6b3084e08f41ffa1c4bb1a"
    sha256 arm64_tahoe:       "4246f77ef31689b3f032673c2329044263511892f0af9038499a56eb2d8ca123"
    sha256 arm64_sequoia:     "d24c8b9c368365528e01b6d722c5cbd70216a6187ee923a25bd7a87903e0addc"
    sha256 arm64_linux:       "b865842727ed2a98e49222407fddfd90eaba24255a226fe4cd4ae2ab144fe3e4"
    sha256 x86_64_linux:      "b5993cafe51e3be451d0985b3a6743d119ad63309fae67cbaf7ce2f81a63651a"
  end

  uses_from_macos "bison" => :build
  uses_from_macos "libxcrypt"

  deny_network_access!

  def install
    # NetBSD uses libexec rather than sbin but Homebrew has non-standard usage of libexec
    system "./configure", "--libexecdir=#{sbin}", "--sysconfdir=#{etc}", *std_configure_args
    system "make", "install"

    etc.install "examples/ftpd.conf"
    etc.install "examples/ftpusers"

    # Temporary compatibility symlinks to be removed in next release
    odie "Remove ftpd symlink and caveat!" if version > "20231001"
    sbin.install_symlink "tnftpd" => "ftpd"
    man8.install_symlink "tnftpd.8" => "ftpd.8"
  end

  def caveats
    <<~EOS
      You may need super-user privileges to run this program properly. See the man
      page for more details.

      "ftpd" command will be replaced by "tnftpd" in next release.
    EOS
  end

  test do
    # running a whole server, connecting, and so forth is a bit clunky and hard
    # to write properly so...
    expected = OS.mac? ? "tnftpd: illegal option -- x" : "tnftpd: invalid option -- 'x'"
    assert_match expected, shell_output("#{sbin}/tnftpd -x 2>&1", 1)
  end
end
