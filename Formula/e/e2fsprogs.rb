class E2fsprogs < Formula
  desc "Utilities for the ext2, ext3, and ext4 file systems"
  homepage "https://e2fsprogs.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/e2fsprogs/e2fsprogs/v1.47.4/e2fsprogs-1.47.4.tar.gz"
  sha256 "2cec05f39c20ee621f14926195664e66e6017190ac8e4bbdb16d86082e43c5da"
  license all_of: [
    "GPL-2.0-or-later",
    "LGPL-2.0-or-later", # lib/ex2fs
    "LGPL-2.0-only",     # lib/e2p
    "MIT",               # lib/et, lib/ss
  ]
  revision 1
  compatibility_version 2
  head "https://git.kernel.org/pub/scm/fs/ext2/e2fsprogs.git", branch: "master"

  livecheck do
    url :stable
    regex(%r{url=.*?/e2fsprogs[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "1cc30632afb6055222a272c7f44b1e7492eb30b30a2de853c50a422f39a3bf9f"
    sha256 arm64_golden_gate: "1bbd36b69630917262035b9b55371b1c330aa8b6165e161015cea9d55c1ee86b"
    sha256 arm64_tahoe:       "560e241def6cb6766b929057f0a916e329cc08ba691325f1a5d3c64b3675ea20"
    sha256 arm64_sequoia:     "a4b29476c1ffca5a81a19ba12de1d2551dda9857effdcb134fc0a6705e6a99a1"
    sha256 arm64_linux:       "af8dd1d3d11baa177ef6a1930bcbe0e5f29c87323b87d8cc686bc626dce2b61c"
    sha256 x86_64_linux:      "e7c4c169143f7c9ac9e52892868b90a0a559d3b34bcb15157c1663261f2ac067"
  end

  keg_only :shadowed_by_macos

  depends_on "pkgconf" => :build
  depends_on "libblkid"
  depends_on "libuuid"

  on_macos do
    depends_on "gettext"
  end

  # These used to also be provided by the `krb5` formula
  link_overwrite "bin/compile_et", "include/com_err.h", "lib/libcom_err.so"
  link_overwrite "share/et/et_c.awk", "share/et/et_h.awk", "share/man/man1/compile_et.1"

  deny_network_access!

  def install
    rm_r(["lib/blkid", "lib/uuid"])

    args = %W[
      --sysconfdir=#{etc}
      --disable-e2initrd-helper
      --disable-libblkid
      --disable-libuuid
    ]
    args += if OS.linux?
      %w[
        --enable-elf-shlibs
        --disable-fsck
        --disable-uuidd
        --without-crond-dir
      ]
    else
      ["--enable-bsd-shlibs"]
    end

    system "./configure", *args, *std_configure_args
    system "make"

    # Fix: lib/libcom_err.1.1.dylib: No such file or directory
    ENV.deparallelize

    system "make", "install"
    system "make", "install-libs"
  end

  test do
    system bin/"lsattr", "-al"
  end
end
