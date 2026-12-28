class Scip < Formula
  desc "Solver for mixed integer programming and mixed integer nonlinear programming"
  homepage "https://scipopt.org", browsed: "2026-09-18"
  url "https://scipopt.org/download/release/scip-10.1.1.tgz"
  sha256 "2c60a7dda949daa2245cc94cbd3bc3cd670d47bf19246262371fe16dfb8d635e"
  license all_of: [
    "Apache-2.0",
    "EPL-1.0", # cppad
    "MIT",     # dejavu
    "SMLNJ",   # amplmp
    "Zlib",    # tinycthread
  ]
  compatibility_version 1

  livecheck do
    url "https://github.com/scipopt/scip"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bc99a68905ef4c9881d076ef2282024a99f091379cd4be2dc0c5767a8151ba0d"
    sha256 cellar: :any, arm64_golden_gate: "5e989703020c0e871de9367d68e98f2e6bcbdbf0c19277daff0cab5246ac2067"
    sha256 cellar: :any, arm64_tahoe:       "b6896da89aad5333b5af830b07437e6cd1d449e6b2da64926bfbf7943dc13753"
    sha256 cellar: :any, arm64_sequoia:     "e2af0bab9e6ff4dfd0520b823f807cb0df744cfe0bd26f7e0f827ec16ee6f9d7"
    sha256 cellar: :any, arm64_linux:       "6368259ea341b3439c4b920ee1a544935e22b4d26babf403d4935b373ca0b018"
    sha256 cellar: :any, x86_64_linux:      "b5ee899ac69a3f2450ce3e652b6e502ce89582242394bb5c42b8f123cc60260b"
  end

  depends_on "cmake" => :build
  depends_on "papilo" => :build # for static libraries
  depends_on "soplex" => :build # for static libraries
  depends_on "boost" => :no_linkage
  depends_on "gcc" # for gfortran
  depends_on "gmp"
  depends_on "ipopt"
  depends_on "mpfr"
  depends_on "openblas"
  depends_on "readline"
  depends_on "tbb"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = ["-DZIMPL=OFF"]
    args += %w[EXE SHARED].map { |type| "-DCMAKE_#{type}_LINKER_FLAGS=-Wl,-dead_strip_dylibs" } if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "check/instances/MIP/enigma.mps"
    pkgshare.install "check/instances/MINLP/gastrans.nl"
    pkgshare.install "check/instances/MIPEX/flugpl_rational.mps"
  end

  test do
    expected = "problem is solved [optimal solution found]"
    assert_match expected, shell_output("#{bin}/scip -f #{pkgshare}/enigma.mps")
    assert_match expected, shell_output("#{bin}/scip -f #{pkgshare}/gastrans.nl")

    command = "set exact enable TRUE read #{pkgshare}/flugpl_rational.mps optimize quit"
    assert_match expected, shell_output("#{bin}/scip -c \"#{command}\"")
  end
end
