class Papilo < Formula
  desc "Parallel Presolve for Integer and Linear Optimization"
  homepage "https://www.scipopt.org", browsed: "2026-09-18"
  url "https://github.com/scipopt/papilo/archive/refs/tags/v3.0.3.tar.gz"
  sha256 "562ef8ad2a5d015f9634a18e441589060e798ecce046401873adedf07c740d13"
  license "Apache-2.0"
  revision 1
  version_scheme 1
  compatibility_version 1

  bottle do
    manifest_sha256 "26c130af7c72a40013e3714af274063252753fc17dfa15f65e51cf14f5486899"
    sha256 cellar: :any, arm64_golden_gate: "c7f375ef0807d242fc44f41aac210f7f4f3a022e6282467d2078f1de9ed73c66"
    sha256 cellar: :any, arm64_tahoe:       "fcc644ca4242e9dd98580d8f3f49b585853ba1d83dfb9bb7147237d31c43cc1f"
    sha256 cellar: :any, arm64_sequoia:     "8de2a0b8099e88a14640e68152d995ed95f0a191f5f3fa9ff9068a97f437dec5"
    sha256 cellar: :any, arm64_linux:       "9c040cb497ffd3f962d6a454f492cdcb988f371259212f5202999e81d03df193"
    sha256 cellar: :any, x86_64_linux:      "a46774875842dea4db328a2c1191899140bd3b7e822d312cf94daf9ad155c5b1"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "gcc" # for gfortran
  depends_on "gmp"
  depends_on "openblas"
  depends_on "tbb"

  deny_network_access!

  def install
    args = %w[
      -DBOOST=ON
      -DGMP=ON
      -DLUSOL=ON
      -DQUADMATH=ON
      -DTBB=ON
      -DBLA_VENDOR=OpenBLAS
    ]
    # Reduce overlinking to xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-B", "papilo-build", "-S", ".", *args, *std_cmake_args
    system "cmake", "--build", "papilo-build"
    system "cmake", "--install", "papilo-build"

    pkgshare.install "test/instances/test.mps"
  end

  test do
    output = shell_output("#{bin}/papilo presolve -f #{pkgshare}/test.mps")
    assert_match "presolving finished after", output
  end
end
