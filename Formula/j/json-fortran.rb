class JsonFortran < Formula
  desc "Fortran 2008 JSON API"
  homepage "https://jacobwilliams.github.io/json-fortran/"
  url "https://github.com/jacobwilliams/json-fortran/archive/refs/tags/10.2.0.tar.gz"
  sha256 "5e42aaf9b96c5c58fde9bc7f522a1f172a4402a1735096af9582d6e37b817d90"
  license "BSD-3-Clause"
  head "https://github.com/jacobwilliams/json-fortran.git", branch: "master"

  bottle do
    manifest_sha256 "284a8ecf7cefa80760b120047c9220b0f1bab440e1960727154c69b66b0a030f"
    sha256 cellar: :any, arm64_golden_gate: "0899c5ef869273fbfeed556f2f57ccdcd1bfcc9f55f16bfb4122f40c8c69cb89"
    sha256 cellar: :any, arm64_tahoe:       "10f734c84b9e96a80e4aa4563718d15dc749be064511af51b5287fbacb013391"
    sha256 cellar: :any, arm64_sequoia:     "a7cc1277cdf3ba39f7f79d6cc8ebff0f18105dc7746ebb2f07f8c9cbd95dac49"
    sha256 cellar: :any, arm64_linux:       "ac6619a73eec699cceede35156832664551a8bd49a4edccb773563146c4d865c"
    sha256 cellar: :any, x86_64_linux:      "8ca1baede41821d3235889bdf473a1f30e5ff08b9f523d60ed905a39e2bc86f8"
  end

  depends_on "cmake" => :build

  depends_on "ford" => :build
  depends_on "gcc" # for gfortran

  deny_network_access!
  def install
    args = %w[
      -DUSE_GNU_INSTALL_CONVENTION:BOOL=TRUE
      -DENABLE_UNICODE:BOOL=TRUE
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"json_test.f90").write <<~FORTRAN
      program example
      use json_module, RK => json_RK
      use iso_fortran_env, only: stdout => output_unit
      implicit none
      type(json_core) :: json
      type(json_value),pointer :: p, inp
      call json%initialize()
      call json%create_object(p,'')
      call json%create_object(inp,'inputs')
      call json%add(p, inp)
      call json%add(inp, 't0', 0.1_RK)
      call json%print(p,stdout)
      call json%destroy(p)
      if (json%failed()) error stop 'error'
      end program example
    FORTRAN
    ENV.prepend_path "PATH", formula_opt_bin("binutils") if OS.linux?
    system "gfortran", "-o", "test", "json_test.f90", "-I#{include}",
                       "-L#{lib}", "-ljsonfortran"
    system "./test"
  end
end
