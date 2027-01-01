class Precice < Formula
  desc "Coupling library for partitioned multi-physics simulations"
  homepage "https://precice.org/"
  url "https://github.com/precice/precice/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "cf60ae64b5f738a45c5bc06e39321c3b3a987f4115b401a30246222194797e99"
  license "LGPL-3.0-or-later"
  revision 2
  head "https://github.com/precice/precice.git", branch: "develop"

  bottle do
    manifest_sha256 "551a8379406e530b48ec89d495888fc0578e80913e667dbfe869f8f396a1a28e"
    sha256 cellar: :any, arm64_golden_gate: "8bd7a7ee56e72a414fc2d96221910f01d2aeb3939c5aa7f7082d427e307dc7a0"
    sha256 cellar: :any, arm64_tahoe:       "a758e8207a645ad0ed162ae9696ff1f62b477eb0ace97582a924f54a1d34c8d6"
    sha256 cellar: :any, arm64_sequoia:     "eebdafaf84bd4e3e80756c22bdd7396e1b4a69b23d94cff1e9ee7cff1e382955"
    sha256 cellar: :any, arm64_linux:       "da75b768ce8448d93a5017fe7cffc46e42f054875a9134868b46c0ab6ce3c89f"
    sha256 cellar: :any, x86_64_linux:      "a6eb977de947837465a5eff330a1a8d5c2997cf13c46af43946fed952516efef"
  end

  depends_on "cmake" => :build

  depends_on "boost"
  depends_on "eigen" => :no_linkage
  depends_on "ginkgo"
  depends_on "kokkos"
  depends_on "numpy"
  depends_on "open-mpi"
  depends_on "petsc"
  depends_on "python@3.15"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = %W[
      -DPRECICE_FEATURE_GINKGO_MAPPING=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"precice-version", "version"
    system bin/"precice-config-doc", "md"
    system bin/"precice-config-validate", pkgshare/"examples/solverdummies/precice-config.xml"
  end
end
