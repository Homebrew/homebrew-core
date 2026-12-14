class Libsepol < Formula
  desc "SELinux binary policy manipulation library"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12.1/libsepol-3.12.1.tar.gz"
  sha256 "cbbbf484ae5f1f8c7ece2b044bf0122e9502684eb4a061f52a8ca2b49e402e63"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libsepol[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f41c5741da823cb0ebda8a1587f253e147630796c38482efea2146617502a903"
    sha256 cellar: :any, arm64_golden_gate: "ff1117c2f28bef42e928bc50af35ea4857c097b5a54057613a4932b512d91180"
    sha256 cellar: :any, arm64_tahoe:       "d3fc3a01444f5ede424f1c7c0ce4b95cb2b1b1725187e06387fdd9ee9a963090"
    sha256 cellar: :any, arm64_sequoia:     "e058c1643bb9e4c29556d985b1d7d0e9c9e9a16b48b760e16ed99d4af5788956"
    sha256 cellar: :any, arm64_linux:       "e0c6cb4da98e16973026c91952eb90292ff7d3c9d766db97f7b526f79267f522"
    sha256 cellar: :any, x86_64_linux:      "178c4c844aa9645a6e11e0deec400b1704bf8ca59b361ed1cdb50f0f03b920a8"
  end

  uses_from_macos "flex" => :build
  uses_from_macos "libarchive" => :test

  on_macos do
    depends_on "coreutils" => :build # for GNU ln
    depends_on "zstd" => :test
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

    system "bsdtar", "-xf", "selinux-policy-targeted-42.8-1.fc44.noarch.rpm"
    policy = "etc/selinux/targeted/policy/policy.35"
    context = "system_u:object_r:httpd_sys_content_t:s0"
    output = shell_output("#{bin}/chkcon #{policy} #{context}")
    assert_equal "#{context} is valid\n", output
  end
end
