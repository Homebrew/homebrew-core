class Adaptivecpp < Formula
  desc "SYCL and C++ standard parallelism for CPUs and GPUs"
  homepage "https://adaptivecpp.github.io/"
  url "https://github.com/AdaptiveCpp/AdaptiveCpp/archive/refs/tags/v26.10.0.tar.gz"
  sha256 "3c8932945eba3039b46b3acfb709a2402a7dda8148ea62a767881addd833eb9b"
  license "BSD-2-Clause"
  compatibility_version 2
  head "https://github.com/AdaptiveCpp/AdaptiveCpp.git", branch: "develop"

  bottle do
    manifest_sha256 "197e43a160312e0922eb4ca82f4be3ef29d9cbb5fe81b5c3b88a38a56542d506"
    sha256 arm64_golden_gate: "3a3c7652bc638e00799f49eee8287ecce83c400fb4b513c1d6c260dfedbe3552"
    sha256 arm64_tahoe:       "b03aa7145c4c95b0eb07bb56a163742e17a95ca172958c93cfab371debbf94e9"
    sha256 arm64_sequoia:     "20564093bcd1393f762ec007ede0922450ab60012db7bbfa5d723f9807909461"
    sha256 arm64_sonoma:      "8f2192a582cefc9512f60f14c6f2b8570f445c0ced4055553755f8760b2f0669"
    sha256 sonoma:            "ca9715cf73fc66f4f305ca7415be18cf892be66cb40e9e5cea1c0e21166e5be3"
    sha256 arm64_linux:       "8d14507b04a9f0e8e0480609fd5d1c421327817145b01f39474e05b78f7bd99d"
    sha256 x86_64_linux:      "4a78902bb2bc797d30058c1b31ac600bb07759f09178112d19dce02305367aa4"
  end

  depends_on "cmake" => :build
  depends_on "lld@22"
  depends_on "llvm@22"

  uses_from_macos "python"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "numactl"
  end

  # Included in not_a_binary_url_prefix_allowlist.json
  # TODO: add on_<system> when autobump supports bumping non-native resources
  resource "metal-cpp" do
    url "https://github.com/apple/metal-cpp/archive/refs/tags/release/metal-cpp_macOS26_iOS26.tar.gz"
    version "macOS26_iOS26"
    sha256 "afe8ac84e227e1e77de0f20164c4eaecb13e39d2dd10a084a52292a9bc2e9475"

    livecheck do
      url "https://raw.githubusercontent.com/AdaptiveCpp/AdaptiveCpp/refs/tags/v#{LATEST_VERSION}/src/runtime/CMakeLists.txt"
      regex(%r{GIT_TAG\s+release/metal-cpp[._-](macOS\d+(?:\.\d+)*_iOS\d+(?:\.\d+)*)}i)
    end
  end

  deny_network_access!

  def install
    llvm_bin = dep("llvm").opt_bin
    lld_bin = dep("lld").opt_bin
    lld_name = OS.mac? ? "ld64.lld" : "ld.lld"

    args = %W[
      -DACPP_LLD_PATH=#{lld_bin}/#{lld_name}
      -DCLANG_EXECUTABLE_PATH=#{llvm_bin}/clang++
      -DWITH_OPENCL_BACKEND=OFF
    ]

    if OS.mac?
      libomp_root = formula_opt_prefix("libomp")
      args += %W[
        -DOpenMP_ROOT=#{libomp_root}
        -DACPP_COMPILER_FEATURE_PROFILE=full
      ]
    end

    # Enable experimental Metal backend for GPU support on macOS
    # https://github.com/AdaptiveCpp/AdaptiveCpp/blob/develop/doc/install-metal.md
    if OS.mac? && MacOS.version >= :tahoe && Hardware::CPU.arm?
      resource("metal-cpp").stage("metal-cpp")
      args += %W[
        -DMETAL_INCLUDE_DIR=#{buildpath}/metal-cpp
        -DWITH_METAL_BACKEND=ON
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Avoid references to Homebrew shims directory
    inreplace prefix/"etc/AdaptiveCpp/acpp-core.json", Superenv.shims_path/ENV.cxx, ENV.cxx

    if OS.mac?
      # we add -I#{libomp_root}/include to default-omp-cxx-flags
      inreplace prefix/"etc/AdaptiveCpp/acpp-core.json",
                "\"default-omp-cxx-flags\" : \"",
                "\"default-omp-cxx-flags\" : \"-I#{libomp_root}/include "
    end

    # Move tools to work around brew's non-executable audit
    (lib/"hipSYCL/llvm-to-backend").install (bin/"hipSYCL/llvm-to-backend").children
  end

  test do
    system bin/"acpp", "--version"

    (testpath/"hellosycl.cpp").write <<~C
      #include <sycl/sycl.hpp>
      int main() {
          sycl::queue q{};
      }
    C
    system bin/"acpp", "hellosycl.cpp", "-o", "hello"
    system "./hello"

    refute_match HOMEBREW_CELLAR.to_s,
                 (etc/"AdaptiveCpp/acpp-core.json").read,
                 "`acpp-core.json` references cellar path(s)"
  end
end
