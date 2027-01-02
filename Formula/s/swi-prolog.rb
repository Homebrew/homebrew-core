class SwiProlog < Formula
  desc "ISO/Edinburgh-style Prolog interpreter"
  homepage "https://www.swi-prolog.org/"
  url "https://www.swi-prolog.org/download/stable/src/swipl-11.0.4.tar.gz"
  sha256 "d25db049f58846c5c3faed19501c0c004d13c568ac5b6e1798357efac6690bb6"
  license "BSD-2-Clause"
  revision 1
  head "https://github.com/SWI-Prolog/swipl-devel.git", branch: "master"

  livecheck do
    url "https://www.swi-prolog.org/download/stable/src/"
    regex(/href=.*?swipl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6d6ffae40ebe87dcebb3b73a601dc621fc5dc49843b6f5f98b0b78a9d8d8f2ac"
    sha256 arm64_golden_gate: "25d640fa6b5b07b61f920b1906791eb9d55830f0b66431a687fd0cb24287e87d"
    sha256 arm64_tahoe:       "92231d5d3de8b3f1153a88a9ba83ae59cffad662add08e3a552a1ed00fa7fe2e"
    sha256 arm64_sequoia:     "6a9833590c32f62767e8f305683a3bbd985d1d0532a7079026622f6b86560abf"
    sha256 arm64_linux:       "c3f1da620494a53c582d5e3fe2d1783cc2de5ee5ab3961f1b0fadf964c808351"
    sha256 x86_64_linux:      "9f45038f89b4da176ac4712f0a6ef948d6cdb0e01e14a201729236ac51fab540"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "berkeley-db@5" # keep berkeley-db < 6 to avoid AGPL incompatibility
  depends_on "cairo"
  depends_on "glib"
  depends_on "gmp"
  depends_on "libarchive"
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pango"
  depends_on "pcre2"
  depends_on "sdl3"
  depends_on "sdl3_image"
  depends_on "unixodbc"
  depends_on "utf8proc"

  uses_from_macos "libedit"
  uses_from_macos "libxcrypt"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove bundled libraries
    rm_r("packages/libedit/libedit")

    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    args = %W[
      -DSWIPL_PACKAGES_JAVA=OFF
      -DSWIPL_PACKAGES_PYTHON=OFF
      -DCMAKE_INSTALL_RPATH=#{loader_path}
      -DSWIPL_CC=#{ENV.cc}
      -DSWIPL_CXX=#{ENV.cxx}
      -DSYSTEM_LIBEDIT=ON
    ]
    # Let Homebrew's build environment handle dependencies
    args << "-DMACOSX_DEPENDENCIES_FROM=None" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.pl").write <<~PROLOG
      test :-
          write('Homebrew').
    PROLOG
    assert_equal "Homebrew", shell_output("#{bin}/swipl -s #{testpath}/test.pl -g test -t halt")
  end
end
