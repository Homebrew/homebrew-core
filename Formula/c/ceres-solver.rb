class CeresSolver < Formula
  desc "C++ library for large-scale optimization"
  homepage "https://ceres-solver.org/"
  license "BSD-3-Clause"
  revision 6
  compatibility_version 1

  stable do
    url "https://ceres-solver.org/ceres-solver-2.2.0.tar.gz"
    sha256 "48b2302a7986ece172898477c3bcd6deb8fb5cf19b3327bc49969aad4cede82d"

    depends_on "gflags"
    depends_on "glog"

    # Backport support for eigen 5.0.0
    patch :DATA # https://github.com/ceres-solver/ceres-solver/commit/f0720aeb84ec7bb479fe3618b30fa54981baf8fd
    patch do
      url "https://github.com/ceres-solver/ceres-solver/commit/f9b7b6651b108136a16df44d91fb31735645f5a7.patch?full_index=1"
      sha256 "019006cc850b19b442e108118c599c98b18af8eb06ab37c22e6698c55d55a512"
      type :backport
    end
  end

  livecheck do
    url "https://ceres-solver.org/installation.html"
    regex(/href=.*?ceres-solver[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "40264dd7ebf6931a4709f338ee750e01128673c6437a3e97549001553a890a0c"
    sha256 cellar: :any, arm64_golden_gate: "b13c31db3aec6885b0badc4fd80eb1e87d166bd940686b71654b65d0d144ba78"
    sha256 cellar: :any, arm64_tahoe:       "486ffab089749f5b096b3cfb52c1b10e3f0aaca5d3382cf4c521b6e61bf5f1ca"
    sha256 cellar: :any, arm64_sequoia:     "bf8efb1c6f5a65f94c3f573e2744cc885d0cf554bfacb17708492b914cc101c1"
    sha256 cellar: :any, arm64_linux:       "7bcb491ab98ea9e5b424415f8bcf211e6763b91ef0eb70cbbf87cfa2bb7f7f71"
    sha256 cellar: :any, x86_64_linux:      "cab30a3afe9ab192d1ade565b72f3707ca6e1caade2f5944054babb5066089e1"
  end

  head do
    url "https://ceres-solver.googlesource.com/ceres-solver.git", branch: "master"

    depends_on "abseil"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "eigen" => :no_linkage
  depends_on "metis"
  depends_on "openblas"
  depends_on "suite-sparse"

  deny_network_access!

  def install
    rm_r "third_party" if build.head?

    system "cmake", "-S", ".", "-B", "homebrew-build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DBUILD_EXAMPLES=OFF",
                    "-DCMAKE_DISABLE_FIND_PACKAGE_TBB=ON", # avoid unused TBB linkage
                    *std_cmake_args
    system "cmake", "--build", "homebrew-build"
    system "cmake", "--install", "homebrew-build"
    pkgshare.install "examples", "data"
  end

  test do
    cp pkgshare/"examples/helloworld.cc", testpath
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(helloworld)
      find_package(Ceres REQUIRED COMPONENTS SuiteSparse)
      add_executable(helloworld helloworld.cc)
      target_link_libraries(helloworld Ceres::ceres)
    CMAKE

    system "cmake", "-S", ".", "-B", "build"
    system "cmake", "--build", "build"
    assert_match "CONVERGENCE", shell_output("./build/helloworld")
  end
end

__END__
diff --git a/CMakeLists.txt b/CMakeLists.txt
index f53e9981b..af932c6a7 100644
--- a/CMakeLists.txt
+++ b/CMakeLists.txt
@@ -234,17 +234,9 @@ unset(CERES_COMPILE_OPTIONS)
 
 # Eigen.
 # Eigen delivers Eigen3Config.cmake since v3.3.3
-find_package(Eigen3 3.3 REQUIRED)
+find_package(Eigen3 3.3.4 REQUIRED NO_MODULE)
 if (Eigen3_FOUND)
   message("-- Found Eigen version ${Eigen3_VERSION}: ${Eigen3_DIR}")
-  if (CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64.*|AARCH64.*)" AND
-      Eigen3_VERSION VERSION_LESS 3.3.4)
-    # As per issue #289: https://github.com/ceres-solver/ceres-solver/issues/289
-    # the bundle_adjustment_test will fail for Eigen < 3.3.4 on aarch64.
-    message(FATAL_ERROR "-- Ceres requires Eigen version >= 3.3.4 on aarch64. "
-      "Detected version of Eigen is: ${Eigen3_VERSION}.")
-  endif()
-
   if (EIGENSPARSE)
     message("-- Enabling use of Eigen as a sparse linear algebra library.")
     list(APPEND CERES_COMPILE_OPTIONS CERES_USE_EIGEN_SPARSE)
