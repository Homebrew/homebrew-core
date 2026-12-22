class Dbcsr < Formula
  desc "Distributed Block Compressed Sparse Row matrix library"
  homepage "https://cp2k.github.io/dbcsr/"
  url "https://github.com/cp2k/dbcsr/releases/download/v2.11.1/dbcsr-2.11.1.tar.gz"
  sha256 "ad936ea6cb2276fbe97463d40b2424f4b0dddd1494f0c85c90657e867db50a65"
  license "GPL-2.0-or-later"
  compatibility_version 2

  bottle do
    manifest_sha256 "665ef39d9bec4e96d5d66b6387c8c2ba59435264af6ca8fa7744ce9d2b2c755d"
    sha256 cellar: :any, arm64_golden_gate: "8471fc81468156e61dce8fdff322b3e6365a13f3633ef8639193b7df6e43578f"
    sha256 cellar: :any, arm64_tahoe:       "3da383b4ef871dd46794abad94dc2489c8ea711069fbdc03d83f7b9761d87362"
    sha256 cellar: :any, arm64_sequoia:     "7c52ca89e8b65af9bec85c8abd9c753bc3ceede9f1f69c2eafec08749685a1c1"
    sha256 cellar: :any, arm64_linux:       "e75d3e1e949709679cdec13d70b35f77c5ae41ae3fbaaa801b324c36e5b28c0d"
    sha256 cellar: :any, x86_64_linux:      "9c1af54491186f671535e8bb66376f5180e6fee7cab7919288f84fffcc5ee953"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "fypp" => :build
  depends_on "gcc" # for gfortran
  depends_on "open-mpi"
  depends_on "openblas"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "libomp"
  end

  allow_network_access! :test

  def install
    rm_r("tools/build_utils/fypp")

    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DUSE_MPI=ON
      -DUSE_MPI_F08=ON
      -DUSE_SMM=blas
      -DWITH_EXAMPLES=OFF
    ]
    if OS.mac?
      args += %W[
        -DOpenMP_Fortran_LIB_NAMES=omp
        -DOpenMP_omp_LIBRARY=#{formula_opt_lib("libomp")}/libomp.dylib
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "examples/dbcsr_example_3.cpp", "examples/dbcsr_example_3.F"
  end

  test do
    if OS.mac?
      require "utils/linkage"
      libgomp = formula_opt_lib("gcc")/"gcc/current/libgomp.dylib"
      refute Utils.binary_linked_to_library?(lib/"libdbcsr.dylib", libgomp), "Unwanted linkage to libgomp!"
      ENV.append_path "CMAKE_PREFIX_PATH", formula_opt_prefix("libomp")
    end

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES Fortran C CXX)
      set(CMAKE_CXX_STANDARD 14)

      find_package(DBCSR CONFIG REQUIRED)
      find_package(MPI)

      set(CMAKE_Fortran_FLAGS "-ffree-form")
      add_executable(dbcsr_example_fortran #{pkgshare}/dbcsr_example_3.F)
      target_link_libraries(dbcsr_example_fortran DBCSR::dbcsr)

      add_executable(dbcsr_example_cpp #{pkgshare}/dbcsr_example_3.cpp)
      target_link_libraries(dbcsr_example_cpp DBCSR::dbcsr_c MPI::MPI_CXX)
    CMAKE

    system "cmake", "-S", ".", "-B", ".", "-DCMAKE_BUILD_RPATH=#{lib}"
    system "cmake", "--build", "."
    system "mpirun", "./dbcsr_example_fortran"
    system "mpirun", "./dbcsr_example_cpp"
  end
end
