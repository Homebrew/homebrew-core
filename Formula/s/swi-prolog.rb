class SwiProlog < Formula
  desc "ISO/Edinburgh-style Prolog interpreter"
  homepage "https://www.swi-prolog.org/"
  url "https://www.swi-prolog.org/download/stable/src/swipl-11.0.2.tar.gz"
  sha256 "3b5cb671c550fafedf6df32e5d93239084ca7d528e12b3fd9e1f6c1b23e25907"
  license "BSD-2-Clause"
  head "https://github.com/SWI-Prolog/swipl-devel.git", branch: "master"

  livecheck do
    url "https://www.swi-prolog.org/download/stable/src/"
    regex(/href=.*?swipl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "7efdfa5efcf0f845ad675e5509915f2e06ca0b37b0d2d25ec8c9e215e18db133"
    sha256 arm64_golden_gate: "6820a9e15c908536f1c72338626c028772bbaaac956ccd77732fa2422be5c166"
    sha256 arm64_tahoe:       "599fc09cab1fb0a0fd757fcff42558d4bc6ae7b5dc6d316940ad179a2759a16a"
    sha256 arm64_sequoia:     "6739ea8eafed9ded4e50073b9e3ff4fe047c398666e8be4699ac82221c5b126b"
    sha256 arm64_linux:       "87997c857e842e9c77c1811a9662fc53a31dfca8058916138df22e98e13361f4"
    sha256 x86_64_linux:      "1ef56b845b20743b806baee7dd0146ca6dbf54ad3cbfe2da1e7a174808927b02"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "berkeley-db@5" # keep berkeley-db < 6 to avoid AGPL incompatibility
  depends_on "gmp"
  depends_on "libarchive"
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pcre2"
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

    args = %W[
      -DSWIPL_PACKAGES_GUI=OFF
      -DSWIPL_PACKAGES_JAVA=OFF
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

    # Remove `swipl-win` binary since we build without the GUI components
    rm bin/"swipl-win"
  end

  test do
    (testpath/"test.pl").write <<~PROLOG
      test :-
          write('Homebrew').
    PROLOG
    assert_equal "Homebrew", shell_output("#{bin}/swipl -s #{testpath}/test.pl -g test -t halt")
  end
end
