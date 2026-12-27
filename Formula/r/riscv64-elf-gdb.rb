class Riscv64ElfGdb < Formula
  desc "GNU debugger for riscv64-elf cross development"
  homepage "https://www.gnu.org/software/gdb/"
  url "https://ftpmirror.gnu.org/gdb/gdb-18.1.tar.xz"
  mirror "https://ftp.gnu.org/gnu/gdb/gdb-18.1.tar.xz"
  sha256 "cd9fc3fe2b47743840e42c1592d3d87f8302eb18639c0b8b4ba0898002e2348f"
  license "GPL-3.0-or-later"
  head "https://sourceware.org/git/binutils-gdb.git", branch: "master"

  livecheck do
    formula "gdb"
  end

  bottle do
    rebuild 3
    manifest_sha256 "889b192bc95846539930e4113006561089b892b1ff56d828ef898a1ae4c94e8f"
    sha256 arm64_golden_gate: "a0e43285db595c0278cd8256ba330ed23a28e5965ca6872f816bb1985bba4533"
    sha256 arm64_tahoe:       "3706a13d09750983f51f45915df1d20517295e3117a248f2437b6431fc733c3c"
    sha256 arm64_sequoia:     "2c44979414fc7addb3bf729ca8d9cdef289048d3c21ab9ff868696ca59677c25"
    sha256 arm64_linux:       "a64a4479329a243dbffce2065b940b40822cdeae986ea8a8d1d6f880a2ee2474"
    sha256 x86_64_linux:      "73aa564c1394f019bb2cdd7bad72a1165a524bb773e643c3c86dd2cba8394ff0"
  end

  depends_on "pkgconf" => :build
  depends_on "texinfo" => :build
  depends_on "riscv64-elf-gcc" => :test
  depends_on "gmp"
  depends_on "mpfr"
  depends_on "python@3.15"
  depends_on "readline"
  depends_on "xz" # required for lzma support
  depends_on "zstd"

  uses_from_macos "expat", since: :sequoia # minimum macOS due to python
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Work around `mvwaddstr` and `mvwaddnstr` in macOS ncurses writing nothing,
  # which leaves TUI windows such as `layout regs` empty
  patch do
    file "Patches/gdb/macos-system-ncurses.patch"
    type :unofficial
    resolves "https://github.com/Homebrew/homebrew-core/issues/224294"
  end

  deny_network_access!

  def install
    target = "riscv64-elf"
    args = %W[
      --target=#{target}
      --datarootdir=#{share}/#{target}
      --includedir=#{include}/#{target}
      --infodir=#{info}/#{target}
      --mandir=#{man}
      --disable-binutils
      --disable-nls
      --enable-tui
      --with-curses
      --with-expat
      --with-lzma
      --with-python=#{python3}
      --with-system-readline
      --with-system-zlib
      --with-zstd
    ]

    # Fix `target sim` aborting because macOS `sed` rejects a script used in the build
    # https://sourceware.org/bugzilla/show_bug.cgi?id=35187
    inreplace "sim/Makefile.in", ";p}'", ";p;}'"

    mkdir "build" do
      system "../configure", *args, *std_configure_args
      ENV.deparallelize # Error: common/version.c-stamp.tmp: No such file or directory
      system "make"

      # Don't install bfd or opcodes, as they are provided by binutils
      system "make", "install-gdb"
    end
  end

  test do
    (testpath/"test.c").write "void _start(void) {}"
    # The simulator stops at compressed instructions, which `rv64g` leaves out
    system formula_opt_bin("riscv64-elf-gcc")/"riscv64-elf-gcc", "-march=rv64g", "-g", "-nostdlib", "test.c"
    assert_match "Symbol \"_start\" is a function at address 0x",
          shell_output("#{bin}/riscv64-elf-gdb -batch -ex 'info address _start' a.out")

    # Resuming from a breakpoint aborts if the simulator was built without its modules
    system bin/"riscv64-elf-gdb", "-batch", "-ex", "target sim", "-ex", "load", "-ex", "break _start",
                                "-ex", "run", "-ex", "stepi", "a.out"
  end
end
