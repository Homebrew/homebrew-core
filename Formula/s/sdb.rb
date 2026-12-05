class Sdb < Formula
  desc "Ondisk/memory hashtable based on CDB"
  homepage "https://www.radare.org/"
  url "https://github.com/radareorg/sdb/archive/refs/tags/2.6.4.tar.gz"
  sha256 "f07818d0f9888a1070b3c7acc1c243f0e41fba2ff43c71cd58700ef554d043db"
  license "MIT"
  head "https://github.com/radareorg/sdb.git", branch: "master"

  bottle do
    manifest_sha256 "53001e089c02c51fbca85e679b3bba6058caea06a4a96f637d35df553562ad4c"
    sha256 cellar: :any, arm64_golden_gate: "2929f1d105af7d1c9849ee7dfefab612be14a58b430ba5ada9a80d8c342f38ed"
    sha256 cellar: :any, arm64_tahoe:       "8a23a4f2fcf1142bf86b99ce53eb4afd3a40d36fc405f77cadcdab7249fe4692"
    sha256 cellar: :any, arm64_sequoia:     "a6029a62474ee69354867a2f7f2b14a08e3a56d212f0b86ef170f3f727a9e12a"
    sha256 cellar: :any, arm64_linux:       "7c7eb2fa42716708c7bac1dec5c09b40cde244f57dea2c71c7ecd60d47e03a3c"
    sha256 cellar: :any, x86_64_linux:      "83e233b3d9ea6aa754108cffb651dfae35a2a6ab25f917583537af17953593e0"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "vala" => :build
  depends_on "glib"

  conflicts_with "snobol4", because: "both install `sdb` binaries"

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system bin/"sdb", testpath/"d", "hello=world"
    assert_equal "world", shell_output("#{bin}/sdb #{testpath}/d hello").strip
  end
end
