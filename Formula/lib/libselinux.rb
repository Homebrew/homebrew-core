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
    manifest_sha256 "f5dbc4bc60502879625745e6f3befb2cd9bdc180c94122e809ec16ca55f7c48b"
    sha256 cellar: :any, arm64_linux:  "5561b8cbfee71b7d8e802af5a88d44084837ab1017e326e40c671bcb635be194"
    sha256 cellar: :any, x86_64_linux: "fa6c7f492d7c24cfded111f80f8fc639ff93a2030aa89e1e3cf6c9c7924e88a7"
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
