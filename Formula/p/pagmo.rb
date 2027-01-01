class Pagmo < Formula
  desc "Scientific library for massively parallel optimization"
  homepage "https://esa.github.io/pagmo2/"
  url "https://github.com/esa/pagmo2/archive/refs/tags/v2.20.0.tar.gz"
  sha256 "8d684e9a3667dcccc844489083906c35aba7610594c5fce0f4eccce9c2264f4d"
  license any_of: ["LGPL-3.0-or-later", "GPL-3.0-or-later"]
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "643b32b773de4470370dbc56ca81fee6ccbecfaed08a15e2de8cc6039735c823"
    sha256 cellar: :any, arm64_golden_gate: "ad76dcd22e3eb3ca712b9b4a01a7b4d19ea50955d9ac5ab32b949aa33e7211fc"
    sha256 cellar: :any, arm64_tahoe:       "2027c7f78f5d9b9bd6345f2165780420846c47e8193303a69f0f00cd112f9155"
    sha256 cellar: :any, arm64_sequoia:     "d6334b16f4e17f23de2d163e562e78fdda7ad21b83898be7cfc3a0b37a757fff"
    sha256 cellar: :any, arm64_linux:       "e5f38219c26b630b25b8841ab382f75e172f4070a7574fb6603dd53df9e362fa"
    sha256 cellar: :any, x86_64_linux:      "03dc8755e57d603a47a3a15d358ed5e0389e11338f7efb9b9e48c62b08e2e03f"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "eigen"
  depends_on "nlopt"
  depends_on "tbb"

  deny_network_access!

  def install
    args = %w[
      -DPAGMO_WITH_EIGEN3=ON
      -DPAGMO_WITH_NLOPT=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>

      #include <pagmo/algorithm.hpp>
      #include <pagmo/algorithms/sade.hpp>
      #include <pagmo/archipelago.hpp>
      #include <pagmo/problem.hpp>
      #include <pagmo/problems/schwefel.hpp>

      using namespace pagmo;

      int main()
      {
          // 1 - Instantiate a pagmo problem constructing it from a UDP
          // (i.e., a user-defined problem, in this case the 30-dimensional
          // generalised Schwefel test function).
          problem prob{schwefel(30)};

          // 2 - Instantiate a pagmo algorithm (self-adaptive differential
          // evolution, 100 generations).
          algorithm algo{sade(100)};

          // 3 - Instantiate an archipelago with 16 islands having each 20 individuals.
          archipelago archi{16u, algo, prob, 20u};

          // 4 - Run the evolution in parallel on the 16 separate islands 10 times.
          archi.evolve(10);

          // 5 - Wait for the evolutions to finish.
          archi.wait_check();

          // 6 - Print the fitness of the best solution in each island.
          for (const auto &isl : archi) {
              std::cout << isl.get_population().champion_f()[0] << std::endl;
          }

          return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-I#{include}", "-L#{lib}", "-lpagmo",
                    "-std=c++17", "-o", "test"
    system "./test"
  end
end
