class Libabigail < Formula
  desc "ABI Generic Analysis and Instrumentation Library"
  homepage "https://sourceware.org/libabigail/"
  url "https://mirrors.kernel.org/sourceware/libabigail/libabigail-3.1.tar.xz"
  sha256 "90486c23e5e46135340435bcdbd1d8a8a1a92c1a86c234f6fd109d48c62d4048"
  license "Apache-2.0" => { with: "LLVM-exception" }

  livecheck do
    url "https://mirrors.kernel.org/sourceware/libabigail/"
    regex(/href=.*?libabigail[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "d3531e73d5b6b2e972c85fd58d8d5af77d8c45d6e586f3baad5f1fbca5eab8cf"
    sha256 arm64_linux:  "ed5f6ed67230c3ea6da75c253505674da7ad5635d230b682b1eaaf31b48b0d81"
    sha256 x86_64_linux: "2b56793afdac2041d7094b7629437afe70cf8e11bb77f38473d630822e3d3044"
  end

  head do
    url "https://sourceware.org/git/libabigail.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "elfutils"
  depends_on "libxml2"
  depends_on :linux
  depends_on "xxhash"
  depends_on "xz"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "<dependency name='libc.so.6'/>", shell_output("#{bin}/abilint #{test_fixtures("elf/hello")}")
  end
end
