class JsonFortran < Formula
  desc "Fortran 2008 JSON API"
  homepage "https://jacobwilliams.github.io/json-fortran/"
  url "https://github.com/jacobwilliams/json-fortran/archive/refs/tags/10.0.0.tar.gz"
  sha256 "da1230f175acc1bc582325f39017326232802da3f135adf5da98fda5e239f56b"
  license "BSD-3-Clause"
  head "https://github.com/jacobwilliams/json-fortran.git", branch: "master"

  bottle do
    manifest_sha256 "bb7b1e7ca926ba97f5e0509189fa1212ac09aab55935a81a3090ce70db0fc299"
    sha256 cellar: :any, arm64_golden_gate: "2c0a2e857bc0cd67e536d0ee0f0575c9f34a127d961ec672513c61cfc86efe26"
    sha256 cellar: :any, arm64_tahoe:       "aac7143cc7e9caef1f4cbcafd035abd0c717cbdbd72f184dacdac6c6393a4db0"
    sha256 cellar: :any, arm64_sequoia:     "d938335be6ace13f146df5cae58a852ea79c32b6f1507ca6fca52376f28635ff"
    sha256 cellar: :any, arm64_linux:       "6ed57088d23138454a66c89124eba49e0daa71366ede78c959b541ca075c2b74"
    sha256 cellar: :any, x86_64_linux:      "f9811a347e70d9ffdde5272801664dd43c50e8d0cb15dd31eca11ab4976fa6eb"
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
