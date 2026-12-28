class Lammps < Formula
  desc "Molecular Dynamics Simulator"
  homepage "https://docs.lammps.org/"
  url "https://github.com/lammps/lammps/releases/download/stable_30Sep2026_update2/lammps-src-30Sep2026_update2.tar.gz"
  # lammps releases are named after their release date. We transform it to
  # YYYY-MM-DD (year-month-day) so that we get a sane version numbering.
  # We only track stable releases as announced on the LAMMPS homepage.
  version "20260930-update2"
  sha256 "7514f87229189158911e09562b5649d8d298d4916f6fb204c9057b2e65db7090"
  license "GPL-2.0-only"

  # The `strategy` block below is used to massage upstream tags into the
  # YYYY-MM-DD format we use in the `version`. This is necessary for livecheck
  # to be able to do proper `Version` comparison.
  livecheck do
    url :stable
    regex(/^stable[._-](\d{1,2}\w+\d{2,4})(?:[._-](update\d*))?$/i)
    strategy :github_latest do |json, regex|
      match = json["tag_name"]&.match(regex)
      next if match.blank? || match[1].blank?

      date_str = Date.parse(match[1]).strftime("%Y%m%d")
      match[2].present? ? "#{date_str}-#{match[2]}" : date_str
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "38e21f3c651dc910dec0c473df541512e6fce7ff6a317b50bcc6010e67ed575f"
    sha256 cellar: :any, arm64_golden_gate: "303dc29a6ea9ada297e33f7760d2f1d95aa02e72bb54ee70fcfc8c81fe839b18"
    sha256 cellar: :any, arm64_tahoe:       "14576c2d12226f02d4e08105adac8026ad5df99925d8a67adbd193d56fcbbad9"
    sha256 cellar: :any, arm64_sequoia:     "cc162d032cf4e070a15b6faff1e9d2d6a396d82b364bc1cbe90c786861e3453f"
    sha256 cellar: :any, arm64_linux:       "6967cd6ed7a60610e2efc144faa99fd7618eb457c166a548d941c1ca41004085"
    sha256 cellar: :any, x86_64_linux:      "afb051e0ce00fcf44b4dae2e468f1416a1d736c9fa3a78e76677b5dd0737893a"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "voro++" => :build

  depends_on "fftw"
  depends_on "jpeg-turbo"
  depends_on "kim-api"
  depends_on "libpng"
  depends_on "open-mpi"

  uses_from_macos "curl"
  uses_from_macos "python"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    %w[serial mpi].each do |variant|
      build_omp = "yes"
      build_omp = "no" if variant == "serial"
      build_mpi = "no"
      build_mpi = "yes" if variant == "mpi"
      args = [
        "-S", "cmake", "-B", "build_#{variant}",
        "-C", "cmake/presets/all_on.cmake",
        "-C", "cmake/presets/nolib.cmake",
        "-DPKG_INTEL=no",
        "-DPKG_MBX=no",
        "-DPKG_KIM=yes",
        "-DPKG_VORONOI=yes",
        "-DLAMMPS_MACHINE=#{variant}",
        "-DBUILD_MPI=#{build_mpi}",
        "-DBUILD_OMP=#{build_omp}",
        "-DBUILD_SHARED_LIBS=yes",
        "-DDOWNLOAD_POTENTIALS=OFF",
        "-DFFT=FFTW3",
        "-DWITH_GZIP=yes",
        "-DWITH_JPEG=yes",
        "-DWITH_PNG=yes",
        "-DCMAKE_INSTALL_RPATH=#{rpath}"
      ]
      args << "-DOpenMP_CXX_FLAGS=-I#{formula_opt_include("libomp")}" if OS.mac?
      system "cmake", *args, *std_cmake_args
      system "cmake", "--build", "build_#{variant}"
      system "cmake", "--install", "build_#{variant}"
    end

    pkgshare.install %w[doc tools bench examples]
  end

  test do
    system bin/"lmp_serial", "-in", pkgshare/"bench/in.lj"
    output = shell_output("#{bin}/lmp_serial -h")
    %w[KSPACE RIGID VORONOI].each do |pkg|
      assert_match pkg, output
    end
  end
end
