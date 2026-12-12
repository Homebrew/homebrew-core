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
    manifest_sha256 "dd7062409a0a9695d2918a3b30ff3c22097b096ca5f0c73c08fcad2a6673062e"
    sha256 cellar: :any, arm64_golden_gate: "ddf9b0987a1cd0d6f3e165a827546368a3af13d9b47ae856143b8f7ad983dc53"
    sha256 cellar: :any, arm64_tahoe:       "715ab0590a851da635eb4a7edd4566c39c0232d0489912ec8ac9bdcd9e04f309"
    sha256 cellar: :any, arm64_sequoia:     "4b56c4b8a1597b6f85a0c22875b22401f914c61bd380181dac77e3a57304be1b"
    sha256 cellar: :any, arm64_linux:       "223ef322481d08ab6738609a48053dc550ee0ed0e6a1c2d05d075c90f13b0f5f"
    sha256 cellar: :any, x86_64_linux:      "69ac8d0583898390b4040f1e9745f659584b051cece3343aa116d9dea68300b9"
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
