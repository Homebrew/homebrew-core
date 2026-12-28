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
    manifest_sha256 "534baaae7ea4f71dc08097beb1853cb485633729a6ed61129e21d9b9b34c3e2d"
    sha256 cellar: :any, arm64_golden_gate: "5179e28780acb4b820ab4ea37f46e6942ec6830c71df6d3399440722af542ecf"
    sha256 cellar: :any, arm64_tahoe:       "7d3b0626eae7186e416b73ea0b4eda294b7aeff4d03e94c2ce420bc4566f12a6"
    sha256 cellar: :any, arm64_sequoia:     "83891a42767407cfc957ace7af37100623d723713c9144aee5f1b8b73806e4f4"
    sha256 cellar: :any, arm64_linux:       "dfa13110bf110ca5f29104d7c795ee136a367b146f92143fe6ffdc0705dde0df"
    sha256 cellar: :any, x86_64_linux:      "4077edea5f0a7e5688aa2930af706c5614bc4b89613c7f657c8cf7b05c0d8eaa"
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
