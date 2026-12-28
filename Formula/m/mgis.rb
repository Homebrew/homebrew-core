class Mgis < Formula
  desc "Provide tools to handle MFront generic interface behaviours"
  homepage "https://thelfer.github.io/mgis/web/index.html"
  url "https://github.com/thelfer/MFrontGenericInterfaceSupport/archive/refs/tags/MFrontGenericInterfaceSupport-3.2.tar.gz"
  sha256 "eb526f191cf25437a8398183a50c8264761489aa8d0fa3cedc82b63663031fb2"
  license any_of: ["LGPL-3.0-only", "CECILL-1.0"]
  head "https://github.com/thelfer/MFrontGenericInterfaceSupport.git", branch: "master"

  bottle do
    manifest_sha256 "4c1f76d8e72fdf9fa45a43b4058c1802c88aad47818d3021190e570a43d93216"
    sha256 cellar: :any, arm64_golden_gate: "3eae6899c386f881fcffda88ffaaa657c3927dd5973b6e2a4540773b44625301"
    sha256 cellar: :any, arm64_tahoe:       "b9c475b8b4fcfd8d4cd11399bbeea32fffd64ccf25cda3e9f9c71bc78793351a"
    sha256 cellar: :any, arm64_sequoia:     "842bcbfb50a392dd0498581f2883d154a44a3d205cbe5cadf89b5c3f12f7a706"
    sha256 cellar: :any, arm64_linux:       "3993376e663639b4e15ec2dc27671d1bee699a68a18532ee49297d185a0030b9"
    sha256 cellar: :any, x86_64_linux:      "eb5f75542efcbf4bd27ed447bd690a18ce1705137043f9c7cbdea3d777b21cb4"
  end

  depends_on "cmake" => :build
  depends_on "pybind11" => :build

  depends_on "gcc" # for gfortran
  depends_on "numpy"
  depends_on "python@3.15"
  depends_on "tbb"

  deny_network_access!

  def install
    args = [
      "-Denable-portable-build=ON",
      "-Denable-website=OFF",
      "-Denable-enable-doxygen-doc=OFF",
      "-Denable-c-bindings=ON",
      "-Denable-fortran-bindings=ON",
      "-Denable-python-bindings=ON",
      "-Denable-pybind11=ON",         # requires pybind11
      "-Denable-fenics-bindings=OFF", # experimental and very limited
      "-Denable-julia-bindings=OFF",  # requires CxxWrap library
      "-Denable-enable-static=OFF",
      "-Ddisable_python_library_linking=ON",
      "-DCMAKE_INSTALL_RPATH=#{rpath}",
      "-DPython_ADDITIONAL_VERSIONS=#{Language::Python.major_minor_version python3}",
    ]

    if OS.mac?
      # Use -dead_strip_dylibs to avoid linkage to boost container and graph modules
      # Issue ref: https://github.com/boostorg/boost/issues/985
      module_rpath = rpath(source: prefix/Language::Python.site_packages(python3)/"mgis")
      linker_flags = %W[
        -Wl,-dead_strip_dylibs
        -Wl,-rpath,#{module_rpath}
      ]
      args << "-DCMAKE_MODULE_LINKER_FLAGS=#{linker_flags.join(" ")}"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system python3, "-c", "import mgis.behaviour"
    system python3, "-c", "import mgis.model"
  end
end
