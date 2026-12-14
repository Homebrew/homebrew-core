class Libselinux < Formula
  desc "SELinux library and simple utilities"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12.1/libselinux-3.12.1.tar.gz"
  sha256 "a486a071e7bac9034a0c406d7b50940b2f7f51ebea95a875fbed8a18ac1c1adc"
  license :public_domain
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libselinux[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cfdf10bd3ab8e899c5c97dbf09ac2921c8ddac25f14e7840a65371bfaa0ec4b9"
    sha256 cellar: :any, arm64_linux:  "a165a6c231336b054c0cbbc6d507460d4a8d4fff57864e02b0e75bec7326febe"
    sha256 cellar: :any, x86_64_linux: "d3f773abeac642b13ffa74d8741d8be25bda57523467309bbb619d54ae528a12"
  end

  depends_on "pkgconf" => :build
  depends_on "libsepol"
  depends_on :linux
  depends_on "pcre2"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "SHLIBDIR=#{lib}"
  end

  test do
    assert_match(/^(Enforcing|Permissive|Disabled)$/, shell_output(sbin/"getenforce").chomp)
  end
end
