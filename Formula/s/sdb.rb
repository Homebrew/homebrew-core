class Sdb < Formula
  desc "Ondisk/memory hashtable based on CDB"
  homepage "https://www.radare.org/"
  url "https://github.com/radareorg/sdb/archive/refs/tags/2.6.6.tar.gz"
  sha256 "f1ae8a3ad5ad86ef42110acbd2c2be2f6298a4b2fa07654952e4be7c298f011b"
  license "MIT"
  head "https://github.com/radareorg/sdb.git", branch: "master"

  bottle do
    manifest_sha256 "2c0b3cceb02e8fec233fb4038b528189f19ac148ff7fb6818e68bdf5d0e19c2b"
    sha256 cellar: :any, arm64_golden_gate: "57bc649203b629d4b03651d94c523aed2a8a326fb99ae7f51683f373f26a78f7"
    sha256 cellar: :any, arm64_tahoe:       "eea9931f9652b5ac02dc78b4aa384f50bc94d5b1a939d92588f43f8e6a8670dc"
    sha256 cellar: :any, arm64_sequoia:     "cf873daeb2a52413909c4de7ae29b160ef86fafea76126712d4ee82bb3315bb0"
    sha256 cellar: :any, arm64_linux:       "a7f2874787142071b120c9b2e6ef38b716f8ab96d78b2ddb8be3345f83c97514"
    sha256 cellar: :any, x86_64_linux:      "cc6dd0d48036cb9afa634783c124af6be7bbd0f890799d9b35c60dd7fcad3272"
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
