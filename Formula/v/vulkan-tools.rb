class VulkanTools < Formula
  desc "Vulkan utilities and tools"
  homepage "https://github.com/KhronosGroup/Vulkan-Tools"
  url "https://github.com/KhronosGroup/Vulkan-Tools/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "1fd217d1a7adc4dd224840bd4c606bd8d8423771ce98f7d6288baba2419fccc7"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/Vulkan-Tools.git", branch: "main"

  livecheck do
    url :stable
    regex(/^vulkan-sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ca1dee9e37c946feba31ed43bff2309f0bf363ef5b96ecc1766f42ddc6e684e5"
    sha256               arm64_golden_gate: "3421cffe828d8a72021bb5ae4c0fdcaabc8116eb253c0132958f46a7ea7ca46b"
    sha256               arm64_tahoe:       "e307ae335059165e2d3641e5a84e41b2438269d039912d367c9896ad50ded4e4"
    sha256               arm64_sequoia:     "fae4bba298933a468fb2ddebf4e1beff6c7d19b5a979dc32ea97d284339fef59"
    sha256 cellar: :any, arm64_linux:       "f4d7a842b8968bfcedc7fbfbedee061f6b5a5386ca5dc2995bdbecbfaef51b9c"
    sha256 cellar: :any, x86_64_linux:      "74652f0fb500b0fd1c39441540046344d70e5919970a6e8600a8cca4208437d9"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "glslang"
  depends_on "vulkan-headers"
  depends_on "vulkan-loader"

  on_macos do
    depends_on xcode: :build # for ibtool
    depends_on "molten-vk"
  end

  on_linux do
    depends_on "libx11"
    depends_on "libxcb"
    depends_on "libxkbfile"
    depends_on "libxrandr"
    depends_on "wayland"
    depends_on "wayland-protocols"
  end

  # Restore portability enumeration in vulkaninfo, which the loader still needs for MoltenVK
  patch do
    url "https://github.com/KhronosGroup/Vulkan-Tools/commit/bb88c84b1bd11dc17ade8d228e69db09b679fc23.patch?full_index=1"
    sha256 "2fd2db3e239bb8cd4e9ab39a478da507971fef07e013fc9bb384b3e00aed7cfa"
    type :unofficial
    resolves "https://github.com/KhronosGroup/Vulkan-Tools/pull/1303"
  end

  deny_network_access!

  def install
    args = [
      "-DBUILD_ICD=ON",
      "-DBUILD_CUBE=ON",
      "-DBUILD_VULKANINFO=ON",
      "-DINSTALL_ICD=OFF", # we will manually place it in a nonconflicting location
      "-DGLSLANG_INSTALL_DIR=#{formula_opt_prefix("glslang")}",
      "-DVULKAN_HEADERS_INSTALL_DIR=#{formula_opt_prefix("vulkan-headers")}",
      "-DVULKAN_LOADER_INSTALL_DIR=#{formula_opt_prefix("vulkan-loader")}",
      "-DCMAKE_INSTALL_RPATH=#{rpath(target: formula_opt_lib("vulkan-loader"))}",
    ]
    args += if OS.mac?
      # use the loader's ICD discovery instead of bundling MoltenVK and KosmicKrisp
      ["-DAPPLE_USE_SYSTEM_ICD=ON"]
    else
      [
        "-DBUILD_WSI_DIRECTFB_SUPPORT=OFF",
        "-DBUILD_WSI_WAYLAND_SUPPORT=ON",
        "-DBUILD_WSI_XCB_SUPPORT=ON",
        "-DBUILD_WSI_XLIB_SUPPORT=ON",
      ]
    end
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (lib/"mock_icd").install (buildpath/"build/icd/VkICD_mock_icd.json").realpath,
                             shared_library("build/icd/libVkICD_mock_icd")

    return unless OS.mac?

    loader = formula_opt_lib("vulkan-loader")/shared_library("libvulkan", Formula["vulkan-loader"].version.to_s)
    prefix.glob("cube/*.app/Contents/Frameworks").each do |framework_dir|
      ln_sf loader, framework_dir, verbose: true
    end

    (bin/"vkcube").write_env_script "/usr/bin/open", "-a #{prefix}/cube/vkcube.app", {}
    (bin/"vkcubepp").write_env_script "/usr/bin/open", "-a #{prefix}/cube/vkcubepp.app", {}
  end

  def caveats
    <<~EOS
      The mock ICD files have been installed in
        #{opt_lib}/mock_icd
      You can use them with the Vulkan Loader by setting
        export VK_ICD_FILENAMES=#{opt_lib}/mock_icd/VkICD_mock_icd.json
    EOS
  end

  test do
    with_env(VK_ICD_FILENAMES: lib/"mock_icd/VkICD_mock_icd.json") do
      assert_match "Vulkan Mock Device", shell_output("#{bin}/vulkaninfo --summary")
    end

    return if !OS.mac? || (Hardware::CPU.intel? && ENV["HOMEBREW_GITHUB_ACTIONS"])

    # Disable Metal argument buffers for macOS Sonoma on arm
    ENV["MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS"] = "0" if MacOS.version == :sonoma

    with_env(XDG_DATA_DIRS: testpath) do
      assert_match "DRIVER_ID_MOLTENVK", shell_output("#{bin}/vulkaninfo --summary")
    end
  end
end
