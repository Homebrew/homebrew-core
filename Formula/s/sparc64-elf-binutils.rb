class Sparc64ElfBinutils < Formula
  desc "GNU Binutils for sparc64-elf cross development"
  homepage "https://www.gnu.org/software/binutils/"
  url "https://ftpmirror.gnu.org/binutils/binutils-2.47.tar.bz2"
  mirror "https://ftp.gnu.org/gnu/binutils/binutils-2.47.tar.bz2"
  sha256 "3068128c75cda9f898ccb4211d360246e8e195ffcc9dfb655b23ae23a54800e8"
  license "GPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    formula "binutils"
  end

  depends_on "pkgconf" => :build
  depends_on "zstd"

  on_system :linux, macos: :ventura_or_newer do
    depends_on "texinfo" => :build
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    target = "sparc64-elf"
    system "./configure", "--target=#{target}",
                          "--prefix=#{prefix}",
                          "--libdir=#{lib}/#{target}",
                          "--infodir=#{info}/#{target}",
                          "--with-system-zlib",
                          "--with-zstd",
                          "--disable-nls"
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test-s.s").write <<~SPARC64
      .section .text
      .globl _start
      _start:
          mov 42, %o0
          mov 42, %o1
    SPARC64

    system bin/"sparc64-elf-as", "-o", "test-s.o", "test-s.s"
    assert_match "file format elf64-sparc",
                 shell_output("#{bin}/sparc64-elf-objdump -a test-s.o")
    assert_match "f()", shell_output("#{bin}/sparc64-elf-c++filt _Z1fv")
  end
end
