class VulkanLoader < Formula
  desc "Vulkan ICD Loader"
  homepage "https://github.com/KhronosGroup/Vulkan-Loader"
  url "https://github.com/KhronosGroup/Vulkan-Loader/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "9cee8f35624609197e5d9893867bd49b6be2c527099925bf782c916883abaff3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/Vulkan-Loader.git", branch: "main"

  livecheck do
    url :stable
    regex(/^vulkan-sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "64d83ca528ee319297653d6dbdb794e9e43694188c43a6a01728d4224308a967"
    sha256 arm64_golden_gate: "25eff1e1d311f2558ead0df7602d4a3073566eb9533ff64aaf010490a4dffa0d"
    sha256 arm64_tahoe:       "5aeafe9494d46958e92cadea2e964f6072d484498dcd3631815901985de8847d"
    sha256 arm64_sequoia:     "59d44afe10ba6287295d2f1f678fa3625a685c1965e18bd2b81b25d631a32934"
    sha256 arm64_linux:       "b3b0a867c494d9cdc7cd25ad9e6a0d25542b1e22adf195bb479c389a875b282f"
    sha256 x86_64_linux:      "b7b7b44710bb061f3ce6c9e9dd8c647f2f99c238816c48bd2f502f98817e7967"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "vulkan-headers"

  on_linux do
    depends_on "libxrandr" => :build
    depends_on "libx11"
    depends_on "libxcb"
    depends_on "wayland"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DVULKAN_HEADERS_INSTALL_DIR=#{formula_opt_prefix("vulkan-headers")}",
                    "-DCMAKE_INSTALL_INCLUDEDIR=#{formula_opt_include("vulkan-headers")}",
                    "-DCMAKE_INSTALL_SYSCONFDIR=#{etc}",
                    "-DFALLBACK_CONFIG_DIRS=#{etc}/xdg:/etc/xdg",
                    "-DFALLBACK_DATA_DIRS=#{HOMEBREW_PREFIX}/share:/usr/local/share:/usr/share",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <vulkan/vulkan_core.h>
      int main() {
        uint32_t version;
        vkEnumerateInstanceVersion(&version);
        return (version >= VK_API_VERSION_1_1) ? 0 : 1;
      }
    C
    system ENV.cc, "-o", "test", "test.c", "-I#{formula_opt_include("vulkan-headers")}",
                   "-L#{lib}", "-lvulkan"
    system "./test"
  end
end
