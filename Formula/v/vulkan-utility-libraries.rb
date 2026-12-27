class VulkanUtilityLibraries < Formula
  desc "Utility Libraries for Vulkan"
  homepage "https://github.com/KhronosGroup/Vulkan-Utility-Libraries"
  url "https://github.com/KhronosGroup/Vulkan-Utility-Libraries/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "41af4da957498ec60097b0a06c3cb24472dad1caa2f04e0a3c3ab3b9713e02b6"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/Vulkan-Utility-Libraries.git", branch: "main"

  livecheck do
    url :stable
    regex(/^vulkan-sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "de97fcd0cecf4da809a92ad6e477359ef26824bc05f228177b32d2c3f7d2246c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "62e582f2147cbb802e9f565ac706b28e3274a3b3f03162a1cdc64d32e3cfe94f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "70e9d58b3ea4c7bf2a855c92787278170be7559aeb292c4ef531a45ce88d2f11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7abe130b271cf610c5bd0b0b68a19d251c41069fd2448c96850f398fb8584db0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "099133f21e6a75695034dd2c79ce0094284ad16f0c2aba543b3217678aeb808e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "df257a4a733cc37f18c75e173880656221afdccdc48faf73df6528b2eb092901"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "vulkan-headers"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <vulkan/layer/vk_layer_settings.h>
      int main() {
        VkLayerSettingEXT s;
        s.pLayerName = "VK_LAYER_LUNARG_test";
        s.pSettingName = "test_setting";
        s.type = VK_LAYER_SETTING_TYPE_INT32_EXT;
        s.valueCount = 1;
        int vals[1] = {5};
        s.pValues = &vals;

        printf("%s\\n", s.pLayerName);

        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-o", "test"
    system "./test"
  end
end
