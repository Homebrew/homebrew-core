class Manifold < Formula
  desc "Geometry library for topological robustness"
  homepage "https://github.com/elalish/manifold"
  url "https://github.com/elalish/manifold/releases/download/v3.5.5/manifold-3.5.5.tar.gz"
  sha256 "5b5bb677e819a73a7b4ac96bbf95d35120b2fc324bb22446a6b717a30bca82c0"
  license "Apache-2.0"
  revision 1

  bottle do
    manifest_sha256 "fa0886bebbb8c1d885e0f6cbdeb685f6d5ef3bbaf703941333c15ca05a92465d"
    sha256 cellar: :any, arm64_golden_gate: "7caebf6acbe95cce768cede617ef0003c818680110576cf8bea6b60416d26f2c"
    sha256 cellar: :any, arm64_tahoe:       "cc540f9cc80fdae984bba5230027c1052e9d18928946bfcedbc183be3cdefecf"
    sha256 cellar: :any, arm64_sequoia:     "2f05d47b4169655b89e4cd1da9dbdfb72dbe42356f75c8b588d6e3ee8890c4a6"
    sha256 cellar: :any, arm64_linux:       "9f52f8542f0f7c4ee6f3c2b284f77b64128a5d5cbb7abcd46ce731c7b5147b72"
    sha256 cellar: :any, x86_64_linux:      "06daef57aab819c3c6501ca70e3274906160b2c8d889c4eb27dad0c0ba531ea7"
  end

  depends_on "cmake" => :build
  depends_on "clipper2"
  depends_on "tbb"

  deny_network_access!

  def install
    args = %w[
      -DMANIFOLD_DOWNLOADS=OFF
      -DMANIFOLD_PAR=ON
      -DMANIFOLD_TEST=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "extras/large_scene_test.cpp"
  end

  test do
    system ENV.cxx, pkgshare/"large_scene_test.cpp",
                    "-std=c++17", "-I#{include}", "-L#{lib}", "-lmanifold",
                    "-o", "test"
    assert_match "nTri = 91814", shell_output("./test")
  end
end
