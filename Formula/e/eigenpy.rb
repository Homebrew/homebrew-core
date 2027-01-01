class Eigenpy < Formula
  desc "Python bindings of Eigen library with Numpy support"
  homepage "https://github.com/stack-of-tasks/eigenpy"
  url "https://github.com/stack-of-tasks/eigenpy/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "4cdd66deb0002506ad38502b11db0f49510170e36d29f06b3252c8a731b4dc4e"
  license "BSD-2-Clause"
  revision 2
  compatibility_version 1
  head "https://github.com/stack-of-tasks/eigenpy.git", branch: "devel"

  bottle do
    manifest_sha256 "cc2a601f52174ecfe9da6c5fd4ba44348e7d08a519d1a999d698798bca10e2d7"
    sha256 cellar: :any, arm64_golden_gate: "6521aa4f8e66f3455f1676d3e8a72328bbf5eb0f94972328b6a79fd203a49f9b"
    sha256 cellar: :any, arm64_tahoe:       "8e6b45a03b759bda1a33e92300d9286bab1b3e69cc96a176aae497a51325f1f0"
    sha256 cellar: :any, arm64_sequoia:     "81ec4f19a54c7a218342f2a18de5f41ebebd2e09ec958f6ebd7712f72cc8c58f"
    sha256 cellar: :any, arm64_linux:       "3fdc44f00843f7b6207b335a7e0456f0962443e247831c8ba9dcc167ecb89859"
    sha256 cellar: :any, x86_64_linux:      "7f44e954d06aadf91e05e1c71d10749a8f18fef3bed5d7c9d1c017534ae998a5"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "pkgconf" => :build
  depends_on "boost-python3"
  depends_on "eigen"
  depends_on "numpy"
  depends_on "python@3.15"
  depends_on "scipy"

  resource "jrl-cmakemodules" do
    url "https://github.com/jrl-umi3218/jrl-cmakemodules/archive/refs/tags/v2.4.0.tar.gz"
    sha256 "1e810d43d471e9a172458187fd5ec0746d3155e173f4fb387e6c7fb56906d359"

    livecheck do
      url :url
    end
  end

  deny_network_access!

  def install
    resource("jrl-cmakemodules").stage buildpath/"jrl-cmakemodules"

    site_packages = Language::Python.site_packages(python3)
    ENV.prepend_path "PYTHONPATH", formula_opt_prefix("numpy")/site_packages
    ENV.prepend_path "Eigen3_DIR", Formula["eigen"].opt_share/"eigen3/cmake"

    eigenpy_site_packages = prefix/Language::Python.site_packages(python3)/"eigenpy"
    args = %W[
      -DPYTHON_EXECUTABLE=#{python3}
      -DBUILD_UNIT_TESTS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath(source: eigenpy_site_packages)}
      -DJRL_CMAKEMODULES_SOURCE_DIR=#{buildpath}/jrl-cmakemodules
    ]
    if OS.mac?
      # RPATH for Python module to hide `brew linkage` missing RPATH error
      pywrap_rpath = rpath(source: prefix/site_packages/"eigenpy")
      # Avoid linkage to boost container and graph modules
      # Issue ref: https://github.com/boostorg/boost/issues/985
      args += [
        "-DCMAKE_MODULE_LINKER_FLAGS=-Wl,-dead_strip_dylibs -Wl,-rpath,#{pywrap_rpath}",
        "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs",
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system python3, "-c", <<~PYTHON
      import numpy as np
      import eigenpy

      A = np.random.rand(10,10)
      A = 0.5*(A + A.T)
      ldlt = eigenpy.LDLT(A)
      L = ldlt.matrixL()
      D = ldlt.vectorD()
      P = ldlt.transpositionsP()

      assert eigenpy.is_approx(np.transpose(P).dot(L.dot(np.diag(D).dot(np.transpose(L).dot(P)))),A)
    PYTHON
  end
end
