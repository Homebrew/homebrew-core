class Libselinux < Formula
  desc "SELinux library and simple utilities"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12/libselinux-3.12.tar.gz"
  sha256 "ba3734aca752ddb6cd53cd9f666e7582ee2f55ba8163a09c2c493d0377ac1b49"
  license :public_domain
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libselinux[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2de8d4255e0f634c032816c209d9e3604d1a6e4e980da9c0e178e47a955a054e"
    sha256 cellar: :any, arm64_linux:  "c997ac2e0dde0159775d383a9a40aa9dea9449d1076963b7a046263ed09bcad7"
    sha256 cellar: :any, x86_64_linux: "1249c10e7d9e630a71a252d7988d2f5bffa0144174e5c80ff705b89470ec0968"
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
