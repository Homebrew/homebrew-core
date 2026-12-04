class Libsepol < Formula
  desc "SELinux binary policy manipulation library"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12/libsepol-3.12.tar.gz"
  sha256 "f9dfe54886e4ed171568ffda2a3592312191fa6c021aa50523c626fbc9e30c77"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libsepol[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "76aa9af90b86457ed4ba1af50d51abf344ee814e8910203707fbec57f713e391"
    sha256 cellar: :any, arm64_golden_gate: "bed141bbebc8e3ba753f8e6f981a278b99afe34f6338ab497ff9754bcba12170"
    sha256 cellar: :any, arm64_tahoe:       "bc5fc3681cc2566ff50156ae1e6938ba1a52531a7bb615210ce1fa5250d800d4"
    sha256 cellar: :any, arm64_sequoia:     "bac7b838fa1544ad30e8e14a247b20df685e6088f2ac2c1226ea84334e884d1a"
    sha256 cellar: :any, arm64_linux:       "d7f169b725fe3568ac28b3d30bb4382775eaf88782be37fcb5c8b7b33a9facb0"
    sha256 cellar: :any, x86_64_linux:      "61e8d38fe2908bb2d002146a78b5db06f4f946e0bdf3c0fdb5c1942b40c1cadf"
  end

  depends_on "rpm2cpio" => :test

  uses_from_macos "flex" => :build
  uses_from_macos "cpio" => :test

  on_macos do
    depends_on "coreutils" => :build # for GNU ln
  end

  resource "homebrew-example-policy", :test do
    url "https://web.archive.org/web/20250912032601/https://dl.fedoraproject.org/pub/fedora/linux/development/rawhide/Server/x86_64/os/Packages/s/selinux-policy-targeted-42.8-1.fc44.noarch.rpm"
    sha256 "f551899bec63f9496e4fda49db734a0dbd740c63537d3d4bf285cc5c742b8c2a"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "SHLIBDIR=#{lib}"
  end

  test do
    resource("homebrew-example-policy").stage testpath

    pipe_output("cpio -idm", shell_output("rpm2cpio selinux-policy-targeted-42.8-1.fc44.noarch.rpm"))
    policy = "etc/selinux/targeted/policy/policy.35"
    context = "system_u:object_r:httpd_sys_content_t:s0"
    output = shell_output("#{bin}/chkcon #{policy} #{context}")
    assert_equal "#{context} is valid\n", output
  end
end
