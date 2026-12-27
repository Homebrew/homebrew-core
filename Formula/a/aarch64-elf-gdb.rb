class Aarch64ElfGdb < Formula
  desc "GNU debugger for aarch64-elf cross development"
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
    manifest_sha256 "42e5d1e92bd163ed65577fb363777b952f71be6e1933c548ab0f1f93e3d6cc75"
    sha256 arm64_golden_gate: "dcd407599dc46d1639b890ed06ae95ae0e17dbd9ab04762ada35941c69d1c746"
    sha256 arm64_tahoe:       "5d453851b917a652c049bfa12ca100adc9df79c60b43e33328d4d8e991878989"
    sha256 arm64_sequoia:     "543c1547192cbda95b6a660adb02358d5543800358e350a603ba193413ba137d"
    sha256 arm64_linux:       "483cb1a388ffce7477ee5a957f7228e38c43095a885edcd949eb3c2086a35996"
    sha256 x86_64_linux:      "356e35b327d3b8312d604d514bfa043c475db18a9e60f690733b16b6ed8f85bc"
  end

  depends_on "pkgconf" => :build
  depends_on "texinfo" => :build
  depends_on "aarch64-elf-gcc" => :test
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
    target = "aarch64-elf"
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

    # Fix missing `target sim` options because macOS `sed` rejects a script used in the build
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
    system "#{formula_opt_bin("aarch64-elf-gcc")}/aarch64-elf-gcc", "-g", "-nostdlib", "test.c"
    assert_match "Symbol \"_start\" is a function at address 0x",
          shell_output("#{bin}/aarch64-elf-gdb -batch -ex 'info address _start' a.out")

    # Options are rejected if the simulator was built without its modules
    system bin/"aarch64-elf-gdb", "-batch", "-ex", "target sim --trace-insn", "a.out"
  end
end
