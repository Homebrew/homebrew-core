class Mlpack < Formula
  desc "Scalable C++ machine learning library"
  homepage "https://www.mlpack.org"
  url "https://mlpack.org/files/mlpack-4.9.0.tar.gz"
  sha256 "f129566bc61a88b9af5fa93543c24763d36cd18f95e72f4453f2ee3eefb2cd5f"
  license all_of: ["BSD-3-Clause", "MPL-2.0", "BSL-1.0", "MIT"]
  head "https://github.com/mlpack/mlpack.git", branch: "master"

  livecheck do
    url "https://www.mlpack.org/download.html"
    regex(/href=.*?mlpack[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "cd0de587a28d674d51a2610dda54c022b567a4cf0cfc9faddf3c1b012c1b60bf"
    sha256 cellar: :any, arm64_golden_gate: "6c3692744f5ede2870da3e3ee424d3e7f892c924bfeddf516072067e60d85d73"
    sha256 cellar: :any, arm64_tahoe:       "2e6b526883e1455de59704ca34e42e2775df5f78bd4d2e04497eb0b5cc9f420f"
    sha256 cellar: :any, arm64_sequoia:     "75c24e1ad876fe3a34c4c07a86cec2988c7d3d40e41b81c57f883f345cca2840"
    sha256 cellar: :any, arm64_sonoma:      "d9cccf1f37ecd870e0441b8602339e0fad4fa45638f7e21c62a87618ca80ce2c"
    sha256 cellar: :any, sonoma:            "e7c72b5ecc5ddb54eff470da1c312508a98d78a269d1b0e7c28682157c9cb00d"
    sha256 cellar: :any, arm64_linux:       "ebae5bee89f2b4dab5fd04eb9d142922260d99967b1c64a952567b752e01056e"
    sha256 cellar: :any, x86_64_linux:      "2750a2505f386a5dd7fd4d31247b0f3b52a4b21b57d121937dba27569e240cb2"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "armadillo"
  depends_on "cereal"
  depends_on "ensmallen"

  resource "stb_image" do
    url "https://raw.githubusercontent.com/nothings/stb/1da9ade1e66195252114f5da497f244704a6c58d/stb_image.h"
    version "2.34"
    sha256 "dfc2aadda6295f67f677587773f25e5bf8c8ad427ed0db7c518525c91e72e020"
  end

  resource "stb_image_write" do
    url "https://raw.githubusercontent.com/nothings/stb/6b5799bae8a1fe3792691ef4b72ae26434c3e799/stb_image_write.h"
    version "1.19"
    sha256 "5d89edc8bffd848f3e138b2a1dbec67aadbed591894bde16ade7c83dc233af9b"
  end

  deny_network_access!

  def install
    resources.each do |r|
      r.stage do
        (include/"stb").install "#{r.name}.h"
      end
    end

    args = %W[
      -DDEBUG=OFF
      -DPROFILE=OFF
      -DBUILD_TESTS=OFF
      -DUSE_OPENMP=OFF
      -DARMADILLO_INCLUDE_DIR=#{formula_opt_include("armadillo")}
      -DENSMALLEN_INCLUDE_DIR=#{formula_opt_include("ensmallen")}
      -DARMADILLO_LIBRARY=#{formula_opt_lib("armadillo")}/#{shared_library("libarmadillo")}
      -DSTB_IMAGE_INCLUDE_DIR=#{include}/stb
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    doc.install Dir["doc/*"]
    (pkgshare/"tests").install "src/mlpack/tests/data" # Includes test data.
  end

  test do
    system bin/"mlpack_knn",
      "-r", "#{pkgshare}/tests/data/GroupLensSmall.csv",
      "-n", "neighbors.csv",
      "-d", "distances.csv",
      "-k", "5", "-v"

    (testpath/"test.cpp").write <<~CPP
      #include <mlpack/core.hpp>

      using namespace mlpack;

      int main(int argc, char** argv) {
        Log::Debug << "Compiled with debugging symbols." << std::endl;
        Log::Info << "Some test informational output." << std::endl;
        Log::Warn << "A false alarm!" << std::endl;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cpp", "-I#{include}", "-L#{formula_opt_lib("armadillo")}",
                    "-larmadillo", "-L#{lib}", "-o", "test"
    system "./test", "--verbose"
  end
end
