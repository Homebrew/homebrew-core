class Shaderc < Formula
  desc "Collection of tools, libraries, and tests for Vulkan shader compilation"
  homepage "https://github.com/google/shaderc"
  license "Apache-2.0"
  compatibility_version 1

  stable do
    url "https://github.com/google/shaderc/archive/refs/tags/v2026.5.tar.gz"
    sha256 "3fc77a44b18ab866009575675fb0cfd0c2953677d78d78e99b787f898c8b0d4b"

    resource "glslang" do
      # https://github.com/google/shaderc/blob/DEPS
      url "https://github.com/KhronosGroup/glslang.git",
          revision: "d1af4663be4afac702c852479b233a93272165b9"
      version "d1af4663be4afac702c852479b233a93272165b9"

      livecheck do
        url "https://raw.githubusercontent.com/google/shaderc/refs/tags/v#{LATEST_VERSION}/DEPS"
        regex(/["']glslang_revision["']:\s*["'](\h+)["']/i)
      end
    end

    resource "spirv-headers" do
      # https://github.com/google/shaderc/blob/DEPS
      url "https://github.com/KhronosGroup/SPIRV-Headers.git",
          revision: "fb1379425b16e58dcbdda7be0f8604a7f5cdce78"
      version "fb1379425b16e58dcbdda7be0f8604a7f5cdce78"

      livecheck do
        url "https://raw.githubusercontent.com/google/shaderc/refs/tags/v#{LATEST_VERSION}/DEPS"
        regex(/["']spirv_headers_revision["']:\s*["'](\h+)["']/i)
      end
    end

    resource "spirv-tools" do
      # https://github.com/google/shaderc/blob/DEPS
      url "https://github.com/KhronosGroup/SPIRV-Tools.git",
          revision: "bae21b0eccf2959ae63addd37723403a30eb1070"
      version "bae21b0eccf2959ae63addd37723403a30eb1070"

      livecheck do
        url "https://raw.githubusercontent.com/google/shaderc/refs/tags/v#{LATEST_VERSION}/DEPS"
        regex(/["']spirv_tools_revision["']:\s*["'](\h+)["']/i)
      end
    end
  end

  bottle do
    manifest_sha256 "b8416ded5dbe21054003c3223298c119703cbb39cac44e456f04da238df2f80a"
    sha256 cellar: :any, arm64_golden_gate: "c5e698726ddd1d198bed0bb98629a368d806734807693cbdb6a4442e44013249"
    sha256 cellar: :any, arm64_tahoe:       "4779bec027f8999f8809b0b5e9ffef6f9828e732edf3f3dc9e175db6a55a237a"
    sha256 cellar: :any, arm64_sequoia:     "30d5ab5629449818562e3b09e75e545978a2111ec7074e3b9fc3af2e44a89d62"
    sha256 cellar: :any, arm64_linux:       "c159abd6ffd984748184f02860f9bf3758d84b4c1af0d1cd560c2762fb519d00"
    sha256 cellar: :any, x86_64_linux:      "e20a788ddde11316b348aa619e19581b203e393e8be0123647699667c397e66d"
  end

  head do
    url "https://github.com/google/shaderc.git", branch: "main"

    resource "glslang" do
      url "https://github.com/KhronosGroup/glslang.git", branch: "main"
    end

    resource "spirv-tools" do
      url "https://github.com/KhronosGroup/SPIRV-Tools.git", branch: "main"
    end

    resource "spirv-headers" do
      url "https://github.com/KhronosGroup/SPIRV-Headers.git", branch: "main"
    end
  end

  depends_on "cmake" => :build

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    resources.each do |res|
      res.stage(buildpath/"third_party"/res.name)
    end

    # Avoid installing packages that conflict with other formulae.
    inreplace "third_party/CMakeLists.txt", "${SHADERC_SKIP_INSTALL}", "ON"
    # patch to fix `target "SPIRV-Tools-opt" that is not in any export set`
    # upstream bug report, https://github.com/google/shaderc/issues/1413
    inreplace "third_party/CMakeLists.txt",
              "set(GLSLANG_ENABLE_INSTALL $<NOT:${SKIP_GLSLANG_INSTALL}>)", ""

    system "cmake", "-S", ".", "-B", "build",
                    "-DSHADERC_SKIP_TESTS=ON",
                    "-DSKIP_GLSLANG_INSTALL=ON",
                    "-DSKIP_SPIRV_TOOLS_INSTALL=ON",
                    "-DSKIP_GOOGLETEST_INSTALL=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <shaderc/shaderc.h>
      int main() {
        int version;
        shaderc_profile profile;
        if (!shaderc_parse_version_profile("450core", &version, &profile))
          return 1;
        return (profile == shaderc_profile_core) ? 0 : 1;
      }
    C
    system ENV.cc, "-o", "test", "test.c", "-I#{include}",
                   "-L#{lib}", "-lshaderc_shared"
    system "./test"
  end
end
