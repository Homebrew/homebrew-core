class SwiProlog < Formula
  desc "ISO/Edinburgh-style Prolog interpreter"
  homepage "https://www.swi-prolog.org/"
  url "https://www.swi-prolog.org/download/stable/src/swipl-11.0.3.tar.gz"
  sha256 "de04ad52e80d89a3eae1ad205ec0af7561d9058bad1148bc0e17929add1a2707"
  license "BSD-2-Clause"
  head "https://github.com/SWI-Prolog/swipl-devel.git", branch: "master"

  livecheck do
    url "https://www.swi-prolog.org/download/stable/src/"
    regex(/href=.*?swipl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9b203aded0a3c353980dda38252728e4a550ada932efa9eb5c04022931f8514f"
    sha256 arm64_golden_gate: "30fc8446823c38dbd0da355de53a9464a51429e9af93f822216fc7dc416919ff"
    sha256 arm64_tahoe:       "7543ca33f2d8e1a5e039834c31b436c5a25b569973f703a2d7e7f87d74c63168"
    sha256 arm64_sequoia:     "779b5cead3bfd0dfbefad6297a81ad9e38fdd129cabba76d0684adbdfeba62a6"
    sha256 arm64_linux:       "07e8c15ef3944ee82d0dd57196b72ac54c0f3bf4303e0f9f309ccaafadb2e00a"
    sha256 x86_64_linux:      "30ac801ab72888cb0a4bcbb8a14b4ea5581d06895aeee9004ac1c7d4f60c5cca"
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
  end

  test do
    (testpath/"test.pl").write <<~PROLOG
      test :-
          write('Homebrew').
    PROLOG
    assert_equal "Homebrew", shell_output("#{bin}/swipl -s #{testpath}/test.pl -g test -t halt")
  end
end
