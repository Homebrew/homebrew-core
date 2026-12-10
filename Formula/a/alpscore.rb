class Alpscore < Formula
  desc "Applications and libraries for physics simulations"
  homepage "https://alpscore.org"
  url "https://github.com/ALPSCore/ALPSCore/archive/refs/tags/v2.3.4.tar.gz"
  sha256 "f58942a6352fa421a30365cfda13c3761119891fdf7f7fdfae8fa37853322656"
  license "MIT"

  bottle do
    manifest_sha256 "a6bf8e16724a450d8a38c5cf5304667ae5a9b5a99dcda09db1c37ed581df7af0"
    sha256 cellar: :any, arm64_golden_gate: "0c54bc0c64c22f3b00bff54d86f79f460882f72efe57568f775ff37ecad1e39c"
    sha256 cellar: :any, arm64_tahoe:       "dc5d881f51c39ed8ea6b158ba017130e2f4e1383f25c74e156ab2e008a5c310d"
    sha256 cellar: :any, arm64_sequoia:     "23f613335b2de32002383f117db063156401b3bec772794de426709d92592cc6"
    sha256 cellar: :any, arm64_linux:       "51cbae65d9ab5b5be206a1d7bce0091fe881815d4d58ca4a87ee743527c23bbb"
    sha256 cellar: :any, x86_64_linux:      "fa67d201477ab00c8307d9bde3c7c822bea92a9e4e6c88087259ba40258c74c4"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "boost" => :no_linkage
  depends_on "eigen" => :no_linkage
  depends_on "hdf5"
  depends_on "open-mpi"

  deny_network_access!

  def install
    args = %W[
      -DALPS_BUILD_SHARED=ON
      -DALPS_CXX_STD=c++14
      -DEIGEN3_INCLUDE_DIR=#{formula_opt_include("eigen")}/eigen3
      -DENABLE_MPI=ON
      -DTesting=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Fix Cellar references
    files_with_cellar_references = [
      share/"alps-utilities/alps-utilities.cmake",
      share/"alps-alea/alps-alea.cmake",
      share/"alps-gf/alps-gf.cmake",
      share/"alps-accumulators/alps-accumulators.cmake",
      share/"alps-mc/alps-mc.cmake",
      share/"alps-params/alps-params.cmake",
      share/"alps-hdf5/alps-hdf5.cmake",
    ]

    inreplace files_with_cellar_references do |s|
      s.gsub!(Formula["open-mpi"].prefix.realpath, formula_opt_prefix("open-mpi"))
      s.gsub!(Formula["hdf5"].prefix.realpath, formula_opt_prefix("hdf5"), audit_result: false)
    end
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <alps/mc/api.hpp>
      #include <alps/mc/mcbase.hpp>
      #include <alps/accumulators.hpp>
      #include <alps/params.hpp>
      using namespace std;
      int main()
      {
        alps::accumulators::accumulator_set set;
        set << alps::accumulators::MeanAccumulator<double>("a");
        set["a"] << 2.9 << 3.1;
        alps::params p;
        p["myparam"] = 1.0;
        cout << set["a"] << endl << p["myparam"] << endl;
      }
    CPP

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.10)
      project(test)
      set(CMAKE_CXX_STANDARD 14)
      set(ALPS_FORCE_NO_COMPILER_CHECK TRUE)
      find_package(HDF5 REQUIRED)
      find_package(ALPSCore REQUIRED mc accumulators params)
      add_executable(test test.cpp)
      target_link_libraries(test ${ALPSCore_LIBRARIES})
    CMAKE

    system "cmake", "-S", ".", "-B", "build"
    system "cmake", "--build", "build"
    assert_equal "3 #2\n1 (type: double) (name='myparam')\n", shell_output("build/test")
  end
end
