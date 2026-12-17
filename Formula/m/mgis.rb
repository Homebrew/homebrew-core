class Mgis < Formula
  desc "Provide tools to handle MFront generic interface behaviours"
  homepage "https://thelfer.github.io/mgis/web/index.html"
  url "https://github.com/thelfer/MFrontGenericInterfaceSupport/archive/refs/tags/MFrontGenericInterfaceSupport-3.1.1.tar.gz"
  sha256 "ab8c0a7589a90701eda3651961987b422b5955e0403b8e775cbfff79fc33e38c"
  license any_of: ["LGPL-3.0-only", "CECILL-1.0"]
  head "https://github.com/thelfer/MFrontGenericInterfaceSupport.git", branch: "master"

  bottle do
    manifest_sha256 "90cafbcbdc7c8aec72485a22aaa8ad48616a663ed93eca888013d6a37ebb4a44"
    sha256 cellar: :any, arm64_golden_gate: "dcfb55faed6dee10fccebc9f17b8f8ccfb18a16203528631170482fe460f6cd2"
    sha256 cellar: :any, arm64_tahoe:       "6558fd11704faa082976d8d9a7a5eaa7f09a1262d48919144d3d68d864e6ebec"
    sha256 cellar: :any, arm64_sequoia:     "7b230d22e07b98b3903324c77380606a7258f3fb3f36d66149b0377580dea177"
    sha256 cellar: :any, arm64_linux:       "17b5f015a75b4ed3d9e997c7a17c2a6dfa24712c01c2c7e47b93acc65a7225d1"
    sha256 cellar: :any, x86_64_linux:      "64f5f80f0dde47590f0d2d0263a382cb5c781d05f2c0bcd033a7a3f0ea3851b9"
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
