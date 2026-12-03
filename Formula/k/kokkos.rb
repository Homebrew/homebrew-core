class Kokkos < Formula
  desc "C++ Performance Portability Ecosystem for parallel execution and abstraction"
  homepage "https://kokkos.org"
  url "https://github.com/kokkos/kokkos/releases/download/5.3.1/kokkos-5.3.1.tar.gz"
  sha256 "7b0f5499a9543ceb2d3741f5c7f07e02821bf1954499ded4d4223054953f8998"
  license "Apache-2.0"
  compatibility_version 2
  head "https://github.com/kokkos/kokkos.git", branch: "develop"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a5ddbf0e4eed31827bb624a06c5643d3cf2a18e37972379fbe908c8253ea3f55"
    sha256 cellar: :any, arm64_golden_gate: "4077a64565ebe2b1ecda45d2e54bd998341d29f9f3701ce029adac7798324ffb"
    sha256 cellar: :any, arm64_tahoe:       "8971ae5c621c8db1f830771ed3a0f623ac74519973ce2dc7bb79120d847b88e8"
    sha256 cellar: :any, arm64_sequoia:     "1810e5a10733e98eb54eb24b2cb178b30bee57a815acf78a9834c3320fdf86fd"
    sha256 cellar: :any, arm64_linux:       "bd7bda945aadce10fb1762fc3307689c909ba9ed0b6352651f075bc34e4a49bb"
    sha256 cellar: :any, x86_64_linux:      "38df2c847f484c407729b16ce2c739381aebd2babd2d82e99b8000a9643b29a1"
  end

  depends_on "cmake" => :build
  depends_on "mdspan" => :no_linkage

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = %W[
      -DKokkos_ENABLE_OPENMP=ON
      -DKokkos_ENABLE_TESTS=OFF
      -DKokkos_ENABLE_EXAMPLES=OFF
      -DKokkos_ENABLE_BENCHMARKS=OFF
      -DKokkos_ENABLE_MDSPAN_EXTERNAL=ON
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Remove Homebrew shim references from installed files
    inreplace bin/"kokkos_launch_compiler", Superenv.shims_path, ""
    inreplace lib/"cmake/Kokkos/KokkosConfigCommon.cmake", Superenv.shims_path, ""
  end

  test do
    (testpath/"minimal.cpp").write <<~CPP
      #include <Kokkos_Core.hpp>
      int main() {
        Kokkos::initialize();
        Kokkos::finalize();
        return 0;
      }
    CPP

    # Platform-specific OpenMP linking flags
    extra_args = if OS.mac?
      %W[-Xpreprocessor -fopenmp -I#{formula_opt_include("libomp")} -L#{formula_opt_lib("libomp")} -lomp]
    else
      # Linux - use GCC's built-in OpenMP
      %w[-fopenmp]
    end

    system ENV.cxx, "minimal.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-lkokkoscore", *extra_args, "-o", "test"
    system "./test"
  end
end
