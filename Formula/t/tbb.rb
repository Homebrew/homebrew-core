class Tbb < Formula
  desc "Rich and complete approach to parallelism in C++"
  homepage "https://uxlfoundation.github.io/oneTBB/"
  url "https://github.com/uxlfoundation/oneTBB/archive/refs/tags/v2023.3.0.tar.gz"
  sha256 "f2d7d19d8ae965723bf28d39325c29b1eee4c2f7529adbd8a5853017014e0c20"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "e1222f7c71ce57529dbe3bc4ddbabf952f7febaf6efaf688e035a9ee2e8fb0c9"
    sha256 cellar: :any, arm64_golden_gate: "0eba2d475191fd415e234942644f48d5a5f3f48a0dee30843f6875dcae94a267"
    sha256 cellar: :any, arm64_tahoe:       "bb0da2f6a4f2d9360ef732529c401ba9d3b6b3323d6612136a3f5ceb69e52ae8"
    sha256 cellar: :any, arm64_sequoia:     "9feb932c2415b7086c3ae49cb7dcf9eb994feff07e8b1dc0a78856a71d90712b"
    sha256 cellar: :any, arm64_linux:       "6a5d614d5f266547e2008f660a4b72712c8ac2963ae1288d6ad069473f2c7d78"
    sha256 cellar: :any, x86_64_linux:      "5989590e2d23fb9d4423d83fa240d84f11b9ac560528c0a2ed7166d1996c9b76"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "swig" => :build
  depends_on "hwloc"

  deny_network_access!

  def install
    site_packages = Language::Python.site_packages(python3)
    tbb_site_packages = prefix/site_packages/"tbb"
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath},-rpath,#{rpath(source: tbb_site_packages)}"

    args = %W[
      -DTBB_TEST=OFF
      -DTCM_TEST=OFF
      -DTBB4PY_BUILD=ON
      -DPYTHON_EXECUTABLE=#{python3}
    ]
    # TCM links with GNU ld's `--version-script`, which Apple's linker doesn't support
    args << "-DTCM_BUILD=OFF" if OS.mac?

    system "cmake", "-S", ".", "-B", "build/shared",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *args, *std_cmake_args
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", ".", "-B", "build/static",
                    "-DBUILD_SHARED_LIBS=OFF",
                    *args, *std_cmake_args
    system "cmake", "--build", "build/static"
    lib.install buildpath.glob("build/static/*/libtbb*.a")
  end

  test do
    # The glob that installs these might fail,
    # so let's check their existence.
    assert_path_exists lib/"libtbb.a"
    assert_path_exists lib/"libtbbmalloc.a"

    (testpath/"cores-types.cpp").write <<~CPP
      #include <cstdlib>
      #include <tbb/task_arena.h>

      int main() {
          const auto numa_nodes = tbb::info::numa_nodes();
          const auto size = numa_nodes.size();
          const auto type = numa_nodes.front();
          return size != 1 || type != tbb::task_arena::automatic ? EXIT_SUCCESS : EXIT_FAILURE;
      }
    CPP

    system ENV.cxx, "cores-types.cpp", "-std=c++14", "-DTBB_PREVIEW_TASK_ARENA_CONSTRAINTS_EXTENSION=1",
                                      "-L#{lib}", "-ltbb", "-o", "core-types"
    system "./core-types"

    (testpath/"sum1-100.cpp").write <<~CPP
      #include <iostream>
      #include <tbb/blocked_range.h>
      #include <tbb/parallel_reduce.h>

      int main()
      {
        auto total = tbb::parallel_reduce(
          tbb::blocked_range<int>(0, 100),
          0.0,
          [&](tbb::blocked_range<int> r, int running_total)
          {
            for (int i=r.begin(); i < r.end(); ++i) {
              running_total += i + 1;
            }

            return running_total;
          }, std::plus<int>()
        );

        std::cout << total << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "sum1-100.cpp", "-std=c++14", "-L#{lib}", "-ltbb", "-o", "sum1-100"
    assert_equal "5050", shell_output("./sum1-100").chomp

    system python3, "-c", "import tbb"
  end
end
