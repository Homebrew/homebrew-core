class Colmap < Formula
  desc "Structure-from-Motion and Multi-View Stereo"
  homepage "https://colmap.github.io/"
  url "https://github.com/colmap/colmap/archive/refs/tags/4.2.1.tar.gz"
  sha256 "15fb9e333541676e4ee9bc5d8ab95a3ed6e549a20eb13fc5aafd04ca06c76c88"
  license "BSD-3-Clause"
  revision 6

  bottle do
    manifest_sha256 "a8bfe5ac9dbe00da13dc7a7493a159b26e41451180740bb861816d97fe52b0d7"
    sha256 cellar: :any, arm64_golden_gate: "0125283e734acb966c19e844a54ebae3b3f826c758162552a66612e77e05fe45"
    sha256 cellar: :any, arm64_tahoe:       "6588bbfc793e8820539c2bb191dadfaeb73c122cae4e88d67db70eb61d2bd25a"
    sha256 cellar: :any, arm64_sequoia:     "bdfd84d7c8af1756be0ee8b8237c4e7de0fcae4aa5407a83e4116460b0bd53b6"
    sha256 cellar: :any, arm64_linux:       "4e11696faa255ab75acbe207169687568b1324428e61e259b101b074566c285d"
    sha256 cellar: :any, x86_64_linux:      "7964db85d81be4952c9ebfd68c34fba38e54cf10f59958819168d5cea32b43d1"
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
