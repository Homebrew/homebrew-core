class VulkanHeaders < Formula
  desc "Vulkan Header files and API registry"
  homepage "https://www.vulkan.org/"
  url "https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "e5c30210ffe513138552c12f5e3cc98224c9982df6ed93a4b7c76e7a8524ac1e"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/Vulkan-Headers.git", branch: "main"

  livecheck do
    url :stable
    regex(/^vulkan-sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2ea2ec1ddc7320be296e63b1826f146acc893ff82601d2590e5f024c51ce3850"
    sha256 cellar: :any_skip_relocation, all: "d8a051e013b3801dbe4dc861b3a701bbd602e922f154350aced59d094f106559"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--install", "build"

    # Build an `:all` bottle
    inreplace include/"vulkan/vulkan.hpp", "/opt/homebrew", HOMEBREW_PREFIX
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <vulkan/vulkan_core.h>

      int main() {
        printf("vulkan version %d", VK_VERSION_1_0);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test"
    system "./test"
  end
end
