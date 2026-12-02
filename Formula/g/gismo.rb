class Gismo < Formula
  desc "C++ library for isogeometric analysis (IGA)"
  homepage "https://gismo.github.io"
  url "https://github.com/gismo/gismo/archive/refs/tags/v26.09.1.tar.gz"
  sha256 "b7fe43911333594fa70a3d361c1a91185a7dd5bcdc4c777f2c3158d263bd06b3"
  license "MPL-2.0"
  head "https://github.com/gismo/gismo.git", branch: "dev"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "77254dc1bf6336e1f4169252c018e0f961c0c9fb018dbba320164c6215961bcd"
    sha256 cellar: :any, arm64_golden_gate: "0fc9e2caaa67be684a5c604ca0eff778e3600fe430a45daf57b71dc5c003f6c6"
    sha256 cellar: :any, arm64_tahoe:       "1723782762e310320c4e4c51eda4cdb5e74dface9a43c31ea507d87d8fc27d0a"
    sha256 cellar: :any, arm64_sequoia:     "cab0008e05fb0a32c66cd3e6e6813962e3093c15358cc45b5f85481a3d27f919"
    sha256 cellar: :any, arm64_linux:       "34589de63f17415a36c8abed1be8dda7f5234586ca23791ab901c52b29468b52"
    sha256 cellar: :any, x86_64_linux:      "9cc994f12f279e08a3eda157d6e3e8fb73953ef4674051b162e6c843834fd562"
  end

  depends_on "cmake" => :build
  depends_on "openblas"
  depends_on "suite-sparse"
  depends_on "superlu"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DGISMO_BUILD_EXAMPLES=OFF
      -DBLA_VENDOR=OpenBLAS
      -DSUPERLUDIR=#{formula_opt_prefix("superlu")}
      -DGISMO_WITH_SUPERLU=ON
      -DUMFPACKDIR=#{formula_opt_prefix("suite-sparse")}
      -DGISMO_WITH_UMFPACK=ON
      -DGISMO_WITH_OPENMP=ON
      -DTARGET_ARCHITECTURE=none
    ]

    # Tweak clang to compile OpenMP parallelized source code
    args << "-DOpenMP_CXX_FLAGS=-Xpreprocessor -fopenmp -I#{formula_opt_include("libomp")}" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <gismo.h>
      using namespace gismo;
      int main()
      {
        gsInfo.precision(3);
        gsVector<> v(4);
        gsMatrix<> M(2,4);
        v.setOnes();
        M.setOnes();
        gsInfo << M*v << std::endl;
      }
    CPP
    system ENV.cxx, "test.cpp", "-I#{include}/gismo", "-std=c++14", "-o", "test"
    assert_equal %w[4 4], shell_output("./test").split
  end
end
