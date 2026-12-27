class Adaptivecpp < Formula
  desc "SYCL and C++ standard parallelism for CPUs and GPUs"
  homepage "https://adaptivecpp.github.io/"
  url "https://github.com/AdaptiveCpp/AdaptiveCpp/archive/refs/tags/v26.10.0.tar.gz"
  sha256 "3c8932945eba3039b46b3acfb709a2402a7dda8148ea62a767881addd833eb9b"
  license "BSD-2-Clause"
  compatibility_version 2
  head "https://github.com/AdaptiveCpp/AdaptiveCpp.git", branch: "develop"

  bottle do
    manifest_sha256 "b3e3aefa2e837b2a3a68908c4029031fc26983fe409244289686fd93ad4f84d3"
    sha256 arm64_golden_gate: "f8ae28065b9c7b0d50291a7a6314fc6e412033aacfc1d44709c8445fb50416d3"
    sha256 arm64_tahoe:       "3ae43bed35c279c287d6cc268dd67eaabbca0ad9e6eb9376c2c91b253aee0d86"
    sha256 arm64_sequoia:     "7542ab8e2e8777b80824dc1491c051b7b862e52d056f517542a17a4c7317f2a6"
    sha256 arm64_linux:       "916ff556cb9b35e74db2d287015fb2e22ab21ce78d29f075a5ff9c88aed6626c"
    sha256 x86_64_linux:      "984a9808cee0ed8631eeb8dbece3262fb4d60e6ab4d36f832d8e60b14a7907d6"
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
