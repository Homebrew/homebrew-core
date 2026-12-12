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
    manifest_sha256 "fefd77bfcbb69037a598849babea95cdbbe3ae62f7189f46514da91cd29bd6a4"
    sha256 cellar: :any, arm64_golden_gate: "6455685317389b3e90ea7f95116ffe001b2e51f6221b41c8a7b46419a0cb5014"
    sha256 cellar: :any, arm64_tahoe:       "fa2f7a30be9d9f01463a3b1a769ab051fb3f61bbfa109f82550d21e3ae97b99d"
    sha256 cellar: :any, arm64_sequoia:     "c27d6da72b344032ddbf9913e7913ef4cabac66f86ed3494f47768542585744e"
    sha256 cellar: :any, arm64_linux:       "c324797f90dd3d1e8b2fc7044d1da484714e6ab5f1ef06de3d66779f1bb2890c"
    sha256 cellar: :any, x86_64_linux:      "8a10b46039b574035e36159b36bf8a6a7aadd1220b539faa2217470392969ac4"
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
