class Colmap < Formula
  desc "Structure-from-Motion and Multi-View Stereo"
  homepage "https://colmap.github.io/"
  url "https://github.com/colmap/colmap/archive/refs/tags/4.2.1.tar.gz"
  sha256 "15fb9e333541676e4ee9bc5d8ab95a3ed6e549a20eb13fc5aafd04ca06c76c88"
  license "BSD-3-Clause"
  revision 5

  bottle do
    rebuild 1
    manifest_sha256 "ea1494bcfb6a1c1fdd8863f68e01378a4fb22fd4f0801b23f65bae8d93bdd74e"
    sha256 cellar: :any, arm64_golden_gate: "340fc97242573de454faf9d5e68804d9a27283c98505002095f81b3c86568afa"
    sha256 cellar: :any, arm64_tahoe:       "98d9378258718e654ce5d3e34c47ebc45aa733a93b22531a2d0d2e5d81b3743b"
    sha256 cellar: :any, arm64_sequoia:     "7bb4396740e9f9edb080be0e0d47b45eb96ca8e570e5f6050c8df4e4a8eb788b"
    sha256 cellar: :any, arm64_linux:       "c073bcab01ed5a38c1deca0286435cca42a8ddea6cdffc76cadbb56edf9862c9"
    sha256 cellar: :any, x86_64_linux:      "6af4880114537b15aa6f080ba9369d82bc873103388ebb539e4b96f48574e18d"
  end

  depends_on "cgal" => :build
  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "ceres-solver"
  depends_on "eigen" => :no_linkage
  depends_on "faiss"
  depends_on "glew"
  depends_on "glog"
  depends_on "gmp"
  depends_on "metis"
  depends_on "mpfr"
  depends_on "onnxruntime"
  depends_on "openimageio"
  depends_on "openssl@4"
  depends_on "qtbase"
  depends_on "qtsvg"
  depends_on "sqlite"
  depends_on "suite-sparse"

  uses_from_macos "curl"

  on_macos do
    depends_on "gflags"
    depends_on "libomp"
  end

  on_linux do
    depends_on "libglvnd"
  end

  # TODO: Restore the poselib dependency when a release includes the required solvers.
  # Release tracking: https://github.com/PoseLib/PoseLib/issues/180
  # Required solver: https://github.com/PoseLib/PoseLib/pull/208
  resource "poselib" do
    url "https://github.com/PoseLib/PoseLib/archive/fa7280fee27f97aff31ae7f98bab7f583fac7d08.tar.gz"
    sha256 "ff1c44342ab2c84ac9ac74c4028762c50d12ab5a483d20466cc1f635fe8f4d1f"
  end

  deny_network_access!

  def install
    resource("poselib").stage do
      system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON",
                      *std_cmake_args(install_prefix: libexec/"poselib")
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    # Keep the private PoseLib available to consumers of COLMAP's CMake package.
    inreplace "cmake/colmap-config.cmake.in", "set(FETCH_POSELIB @FETCH_POSELIB@)",
              <<~CMAKE.chomp
                set(FETCH_POSELIB @FETCH_POSELIB@)
                set(PoseLib_DIR "${PACKAGE_PREFIX_DIR}/libexec/poselib/lib/cmake/PoseLib")
              CMAKE

    args = %w[
      -DCUDA_ENABLED=OFF
      -DFETCH_POSELIB=OFF
      -DFETCH_FAISS=OFF
      -DFETCH_ONNX=OFF
      -DBUILD_SHARED_LIBS=ON
    ]

    args << "-DPoseLib_DIR=#{libexec}/poselib/lib/cmake/PoseLib"

    # Fix library install directory and rpath
    inreplace "CMakeLists.txt", "LIBRARY DESTINATION thirdparty/", "LIBRARY DESTINATION lib/"
    args << "-DCMAKE_INSTALL_RPATH=#{loader_path};#{loader_path}/../libexec/poselib/lib"
    openssl_prefix = dep("openssl").opt_prefix
    args << "-DOPENSSL_ROOT_DIR=#{openssl_prefix}"

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"colmap", "database_creator", "--database_path", (testpath / "db")
    assert_path_exists (testpath / "db")
  end
end
