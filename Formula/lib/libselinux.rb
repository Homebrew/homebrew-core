class Libselinux < Formula
  desc "SELinux library and simple utilities"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12.2/libselinux-3.12.2.tar.gz"
  sha256 "1c04b757daeca0d8fdd0977a2c42c8405a42ce05ee37dc2fb38697966dcb65d3"
  license :public_domain
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libselinux[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "25714e5828d5c571cd32e13962faf668f26a4233f8a5a6ad291db43a1a5f0c04"
    sha256 cellar: :any, arm64_linux:  "708d79f518723a46b5e1bd8ced69b84179fd987d794c47442f0bd6344d7b7ffd"
    sha256 cellar: :any, x86_64_linux: "bf9f8151544380c313877d3254b2e4b25daa13c9a256e6d487b0362d6da8790d"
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
