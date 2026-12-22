class Cp2k < Formula
  desc "Quantum chemistry and solid state physics software package"
  homepage "https://www.cp2k.org/"
  url "https://github.com/cp2k/cp2k/releases/download/v2026.2/cp2k-2026.2.tar.bz2"
  sha256 "f9bd86f580f57a53a0768c0045d1417f9f9a1d66d851ed7f662f496200043373"
  license "GPL-2.0-or-later"
  revision 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "cee4b5e70c89ebe06fbff713afc19ff912d76e3d8e313b4833c12b1a3df92dc0"
    sha256 arm64_golden_gate: "fac22451d3fabfa0b5f2aad55c27b6cb8367774793d5a7e00c420a1becb35407"
    sha256 arm64_tahoe:       "0ced8d7614fc97e9c77e38a265663d0bcfc1cd2e7811f1469b964600fc0eca2f"
    sha256 arm64_sequoia:     "e864befabfaa0c96fab46f0e12bebaaac571798abceeb08a08ac650d5b931092"
    sha256 arm64_linux:       "1e570cebcd3cc2ad6494129cf94b21fd1ac97b3b3d4a8c955addede4cc2268c6"
    sha256 x86_64_linux:      "c4380effdc87b591355b8d976a3b6f86b66f7932ebcbbc6f366f4c440e287c22"
  end

  depends_on "cmake" => :build
  depends_on "fypp" => :build
  depends_on "pkgconf" => :build

  depends_on "dbcsr"
  depends_on "fftw"
  depends_on "gcc" # for gfortran
  depends_on "libint"
  depends_on "libxc"
  depends_on "open-mpi"
  depends_on "openblas"
  depends_on "scalapack"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "libomp"
  end

  allow_network_access! :test

  def install
    # Avoid over-optimizing fortran code as we don't have a shim for gfortran
    optflags = ENV["HOMEBREW_OPTFLAGS"].to_s.split.join(";")
    inreplace "cmake/CompilerConfiguration.cmake", "-march=native;-mtune=native", optflags

    # Avoid trying to access /proc/self/statm on macOS
    ENV.append "FFLAGS", "-D__NO_STATM_ACCESS" if OS.mac?

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DCMAKE_INSTALL_LIBDIR=#{lib}
      -DCP2K_BLAS_VENDOR=OpenBLAS
      -DCP2K_USE_FFTW3=ON
      -DCP2K_USE_LIBINT2=ON
      -DCP2K_USE_LIBXC=ON
      -DCP2K_USE_MPI=ON
      -DCP2K_USE_MPI_F08=ON
    ]
    if OS.mac?
      args += %W[
        -DOpenMP_Fortran_LIB_NAMES=omp
        -DOpenMP_omp_LIBRARY=#{formula_opt_lib("libomp")}/libomp.dylib
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args.reject { |s| s["CMAKE_INSTALL_LIBDIR"] }
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    (pkgshare/"tests").install "tests/Fist/water.inp"
  end

  test do
    if OS.mac?
      require "utils/linkage"
      libgomp = formula_opt_lib("gcc")/"gcc/current/libgomp.dylib"
      refute Utils.binary_linked_to_library?(lib/"libcp2k.dylib", libgomp), "Unwanted linkage to libgomp!"
    end

    system formula_opt_bin("open-mpi")/"mpirun", bin/"cp2k.psmp", pkgshare/"tests/water.inp"
  end
end
