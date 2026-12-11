class Openturns < Formula
  desc "Probabilistic modelling and uncertainty quantification library"
  homepage "https://github.com/openturns/openturns"
  url "https://github.com/openturns/openturns/archive/refs/tags/v1.28.tar.gz"
  sha256 "8d81ed39004c06b7d5e628daca545a09e4f6b04f790ce33acd4146473b61e1fa"
  license "LGPL-3.0-or-later"
  revision 1
  head "https://github.com/openturns/openturns.git", branch: "master"

  bottle do
    manifest_sha256 "b15c2b1a4df4cf5ba32bc9d5346ec29eb8a71cee2b1afa04537f6d330f190b1c"
    sha256 arm64_golden_gate: "0ffee060b3afd1532b361a773c2c91d60280c71d1c73d5f90346d18eef83e81b"
    sha256 arm64_tahoe:       "17a15089d910c575ceb34661c9e11a5cfb84179b68329998abe5a3ca8ee11f16"
    sha256 arm64_sequoia:     "0f96ce26d9d39faa1ec79b91bcd92fb461fd3fc1fa79e4be8337eadc51308012"
    sha256 arm64_linux:       "eb3f8708109f4d01220253a42032e77509ba8220388da5aa7df9ada3e8d081e2"
    sha256 x86_64_linux:      "a0359e9d3957d36bb2fb999023618928bc2a5aa70a5aef1f104693de0161d84a"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "nanoflann" => :build
  depends_on "spectra" => :build

  depends_on "cminpack"
  depends_on "hdf5"
  depends_on "highs"
  depends_on "ipopt"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "nlopt"
  depends_on "pagmo"
  depends_on "primesieve"
  depends_on "tbb"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "openblas"
  end

  deny_network_access!

  def install
    args = %w[
      -DBUILD_PYTHON=OFF
      -DCMAKE_UNITY_BUILD=ON
      -DCMAKE_UNITY_BUILD_BATCH_SIZE=32
    ]

    blas_vendor = OS.mac? ? "Apple" : "OpenBLAS"
    args << "-DBLA_VENDOR=#{blas_vendor}"
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <openturns/OT.hxx>
      #include <iostream>
      int main() {
        OT::Normal distribution(0.0, 1.0);
        std::cout << distribution.getMean()[0] << std::endl;
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cpp",
           "-I#{include}", "-L#{lib}", "-lOT", "-o", "test"
    assert_equal "0", shell_output("./test").strip
  end
end
