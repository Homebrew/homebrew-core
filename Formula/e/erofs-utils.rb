class ErofsUtils < Formula
  desc "Utilities for Enhanced Read-Only File System"
  homepage "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git"
  # TODO: see if original url can be restored. It was returning 200 code with empty contents.
  url "https://deb.debian.org/debian/pool/main/e/erofs-utils/erofs-utils_1.9.4.orig.tar.gz"
  mirror "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git/snapshot/erofs-utils-1.9.4.tar.gz"
  sha256 "7d135aa2550326a5acf20f53c518aea5a8900015ce50700044e40f818c31dd80"
  license "GPL-2.0-or-later"
  head "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git", branch: "master"

  livecheck do
    url "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git/refs/"
    regex(/href=.*?erofs-utils[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "199f2f60d85b07c3d50d88a7b8c2a71d899156aff5352b5a5f02923928107bbd"
    sha256 cellar: :any, arm64_golden_gate: "d1343a4930942ac8daa4664e5feb1454aa073ed5b9a392529d60bdeccb9939d2"
    sha256 cellar: :any, arm64_tahoe:       "0a77118acf6a7ce5bb1a54820bfd504f2ddccc285bd2dd34c11e58b268337844"
    sha256 cellar: :any, arm64_sequoia:     "6d0b8fe1fc91256cf93fc61b34c1e34d35fd35f078f91f76fc455f40f1d65718"
    sha256 cellar: :any, arm64_linux:       "1f7cd1c9f563e3c34cd3a70d038fac0f3dbc4507076251ee139dcea9af5aa68d"
    sha256 cellar: :any, x86_64_linux:      "8b1ed5183e1362d29c866a13d1db56514412fdde2a227d855c82fbb9ebbc631f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "lz4"
  depends_on "xz"

  on_linux do
    depends_on "libfuse"
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Link to liblzma from brew rather than system
    ENV.append "LDFLAGS", "-L#{formula_opt_lib("xz")}"

    args = %w[
      --disable-silent-rules
      --enable-lz4
      --enable-lzma
      --without-selinux
    ]

    # Enable erofsfuse only on Linux
    args << if OS.linux?
      "--enable-fuse"
    else
      "--disable-fuse"
    end

    system "./autogen.sh"
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"in/test1").write "G'day!"
    (testpath/"in/test2").write "Bonjour!"
    (testpath/"in/test3").write "Moien!"

    # Test mkfs.erofs can make a valid erofsimg.
    #   (Also tests that `lz4` support is properly linked.)
    system bin/"mkfs.erofs", "--quiet", "-zlz4", "test.lz4.erofs", "in"
    assert_path_exists testpath/"test.lz4.erofs"

    # Test mkfs.erofs can make a valid erofsimg.
    #   (Also tests that `lzma` support is properly linked.)
    system bin/"mkfs.erofs", "--quiet", "-zlzma", "test.lzma.erofs", "in"
    assert_path_exists testpath/"test.lzma.erofs"
  end
end
