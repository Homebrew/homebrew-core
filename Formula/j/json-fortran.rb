class JsonFortran < Formula
  desc "Fortran 2008 JSON API"
  homepage "https://jacobwilliams.github.io/json-fortran/"
  url "https://github.com/jacobwilliams/json-fortran/archive/refs/tags/10.1.0.tar.gz"
  sha256 "fbbb8f598c45075f2871ea635ff7da26d5e94b17e43d1762850bdb181724d40c"
  license "BSD-3-Clause"
  head "https://github.com/jacobwilliams/json-fortran.git", branch: "master"

  bottle do
    manifest_sha256 "fb80504986ba3536c05d5734993f2b70fa068b3e219553f56b5c6ee57a5e8ccf"
    sha256 cellar: :any, arm64_golden_gate: "13d3ac0f93ea3722547345b3f4c165a92be09e0a3afc963e1b7cf051b845583a"
    sha256 cellar: :any, arm64_tahoe:       "e45fc0d2a957910401e15ff6f01f9fdce0ab774153698d5340e190a6b4418aac"
    sha256 cellar: :any, arm64_sequoia:     "2692f1de301afd8c94799f91a3e6fab9a386b74496eab350712f2152489dc969"
    sha256 cellar: :any, arm64_linux:       "05fafea041f076d229df759906856000f72b664b3f8bc8d95a048e4d8909f637"
    sha256 cellar: :any, x86_64_linux:      "c86538f1b55540d01c3655f2a477d02ef18ed435a92d4f84c612fa7477fc8366"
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
