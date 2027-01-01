class Cbc < Formula
  desc "Mixed integer linear programming solver"
  homepage "https://github.com/coin-or/Cbc"
  url "https://github.com/coin-or/Cbc/archive/refs/tags/releases/2.10.14.tar.gz"
  sha256 "14eb015ee8cf7f526bf3015e81b4570982708a699c2fefc0bfcc1497f2f19eff"
  license "EPL-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{^releases/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "b36a5786af1535c9950c4d9372f681a5632789dc2e85b24cf0623bfd34057cbb"
    sha256 cellar: :any, arm64_golden_gate: "9c229916f9672ab26a2dd0e89cf7fc2b2ccd03df6249b2ac43a21cd6a33059be"
    sha256 cellar: :any, arm64_tahoe:       "5700b4df2fa78b3198212d8ad01f57502550a66c51278f41aba35a2731085831"
    sha256 cellar: :any, arm64_sequoia:     "982b0a1a2a332d1536ca66d6fc3dea831d6d120d5b424aa5e4e9fddd043814c7"
    sha256 cellar: :any, arm64_linux:       "eb1ab68b9c340efbb29b662f994fbfa9bbbd041ad7c01f7a888c4e98541bf588"
    sha256 cellar: :any, x86_64_linux:      "49103a102574a33ea92168bf7c789132f002882170a1c808b04752cb8bd6d21b"
  end

  depends_on "pkgconf" => [:build, :test]

  depends_on "cgl"
  depends_on "clp"
  depends_on "coinutils"
  depends_on "osi"

  on_macos do
    depends_on "openblas"
  end

  conflicts_with "libcouchbase", because: "both install `cbc` binaries"

  deny_network_access!

  def install
    # Work around for:
    # Error 1: "mkdir: #{include}/cbc/coin: File exists."
    (include/"cbc/coin").mkpath

    system "./configure", "--disable-silent-rules",
                          "--includedir=#{include}/cbc",
                          "--enable-cbc-parallel",
                          *std_configure_args
    system "make", "install"

    pkgshare.install "Cbc/examples"
  end

  test do
    cp_r pkgshare/"examples/.", testpath

    pkg_config_flags = shell_output("pkg-config --cflags --libs cbc").chomp.split
    system ENV.cxx, "-std=c++11", "sudoku.cpp", *pkg_config_flags, "-o", "sudoku"
    assert_match "solution is valid", shell_output("./sudoku")
  end
end
