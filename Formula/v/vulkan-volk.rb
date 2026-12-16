class VulkanVolk < Formula
  desc "Meta loader for Vulkan API"
  homepage "https://github.com/zeux/volk"
  url "https://github.com/zeux/volk/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "95a1baa6c87a59da748f16a8aa96e44e6b2a5ae37d5e4969d6a00f39a0024292"
  license "MIT"
  head "https://github.com/zeux/volk.git", branch: "master"

  livecheck do
    url :stable
    regex(/^(?:vulkan[._-])?sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8798d3e1c00442e1a5a888547eff71c7a92835d056ffff66001c394a66f6298a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e5e3eabfc11689ffdd48db3a0fd7484f932a286fa80ff1be1cf316e7e813c04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50490fad08d878f50680caa99edeed91e03c7cc496b0d83f2b83c549827cf42d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cdaaa83056288c58a6942af2b1e52ef03525dfa86555e537fd0a58c866aa1c9f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0488f6e613338bae7c7f20af25d6f7d55a291c67b12097f7674247851c338c52"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4d45e281829f06c4f33b82dc772d3053d31bfcc6ad3ab21c3f3b7c8279e08db5"
  end

  depends_on "cmake" => :build
  depends_on "vulkan-headers" => [:build, :test]
  depends_on "vulkan-loader"

  conflicts_with "volk", because: "both install volkConfig.cmake"

  def volk_static_defines
    res = ""
    on_macos do
      res = "VK_USE_PLATFORM_MACOS_MVK"
    end
    on_linux do
      res = "VK_USE_PLATFORM_XLIB_KHR"
    end
    res
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
           "-DVOLK_INSTALL=ON",
           "-DVULKAN_HEADERS_INSTALL_DIR=#{formula_opt_prefix("vulkan-headers")}",
           "-DVOLK_STATIC_DEFINES=#{volk_static_defines}",
           "-DCMAKE_INSTALL_RPATH=#{rpath(target: formula_opt_lib("vulkan-loader"))}",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include "volk.h"

      int main() {
        VkResult res = volkInitialize();
        if (res == VK_SUCCESS) {
          printf("Result was VK_SUCCESS\\n");
          return 0;
        } else {
          printf("Result was VK_ERROR_INITIALIZATION_FAILED\\n");
          return 1;
        }
      }
    C
    system ENV.cc, testpath/"test.c",
           "-I#{include}", "-L#{lib}",
           "-I#{formula_opt_include("vulkan-headers")}",
           "-lvolk", "-D#{volk_static_defines}",
           "-Wl,-rpath,#{formula_opt_lib("vulkan-loader")}",
           "-o", testpath/"test"
    system testpath/"test"
  end
end
