class PetscComplex < Formula
  desc "Portable, Extensible Toolkit for Scientific Computation (complex)"
  homepage "https://petsc.org/"
  url "https://web.cels.anl.gov/projects/petsc/download/release-snapshots/petsc-3.26.2.tar.gz"
  sha256 "991dfb273ffa2c31d0730c5066ef1a733ffb6bd8c865474ca8bf107caf1d34ca"
  license "BSD-2-Clause"
  compatibility_version 1

  livecheck do
    formula "petsc"
  end

  bottle do
    manifest_sha256 "9bdb670ed71bf554dac643ee1ddf26f5b80d122265070a123ab5d504b92b5adc"
    sha256 arm64_golden_gate: "fc1fdc048eb831ecd355219e927e5cc956d97775f05b3c985646bba13a7a0315"
    sha256 arm64_tahoe:       "6744890b06d4d75001200b7144b5d516cccc1e4496e5dbc1a96607bd28319d9c"
    sha256 arm64_sequoia:     "b359a5ae4017261a4dffe9c4cdba50c791e3f782a81ae3a916b68066478d6300"
    sha256 arm64_linux:       "a0029a5bdec676b29b5ec96837a2ec8c6f2b8397917f5e404bcb69d44a995a7e"
    sha256 x86_64_linux:      "ed39520bc0ecae7dbdf3a42680e9d39b3b96bfd43240f2ac8f6ab98e5d2c47ef"
  end

  depends_on "fftw"
  depends_on "gcc"
  depends_on "hdf5-mpi"
  depends_on "hwloc"
  depends_on "metis"
  depends_on "open-mpi"
  depends_on "openblas"
  depends_on "scalapack"
  depends_on "suite-sparse"

  uses_from_macos "python" => :build

  conflicts_with "petsc", because: "petsc must be installed with either real or complex support, not both"

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}",
                          "--with-debugging=0",
                          "--with-scalar-type=complex",
                          "--with-x=0",
                          "--CC=mpicc",
                          "--CXX=mpicxx",
                          "--F77=mpif77",
                          "--FC=mpif90",
                          "--with-fftw-dir=#{formula_opt_prefix("fftw")}",
                          "--with-hdf5-dir=#{formula_opt_prefix("hdf5-mpi")}",
                          "--with-hdf5-fortran-bindings=1",
                          "--with-metis-dir=#{formula_opt_prefix("metis")}",
                          "--with-scalapack-dir=#{formula_opt_prefix("scalapack")}",
                          "MAKEFLAGS=$MAKEFLAGS"

    # Avoid references to Homebrew shims (perform replacement before running `make`, or else the shim
    # paths will still end up in compiled code)
    inreplace "arch-#{OS.kernel_name.downcase}-c-opt/include/petscconf.h", "#{Superenv.shims_path}/", ""

    system "make", "all"
    system "make", "install"

    # Avoid references to Homebrew shims
    rm(lib/"petsc/conf/configure-hash")

    if OS.mac? || File.foreach("#{lib}/petsc/conf/petscvariables").any? { |l| l[Superenv.shims_path.to_s] }
      inreplace lib/"petsc/conf/petscvariables", "#{Superenv.shims_path}/", ""
    end
  end

  test do
    flags = %W[-I#{include} -L#{lib} -lpetsc]
    flags << "-Wl,-rpath,#{lib}" if OS.linux?
    system "mpicc", share/"petsc/examples/src/ksp/ksp/tutorials/ex1.c", "-o", "test", *flags
    output = shell_output("./test")
    # This PETSc example prints several lines of output. The last line contains
    # an error norm, expected to be small.
    line = output.lines.last
    assert_match(/^Norm of error .+, Iterations/, line, "Unexpected output format")
    error = line.split[3].to_f
    assert (error >= 0.0 && error < 1.0e-13), "Error norm too large"
  end
end
