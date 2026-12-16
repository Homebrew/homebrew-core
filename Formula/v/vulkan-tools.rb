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
    manifest_sha256 "8de8789cbb504688b5b740688eff16adb3abaed362e76929685c1783d1b5211f"
    sha256               arm64_golden_gate: "a9efdfab183d5b6ff4bf8babcb71b856fdd0be5c8385ab8a82a676138d364db4"
    sha256               arm64_tahoe:       "475df8d2d3a13ee803dd7fbec882ba1979e4c3e62270df35e37159e3cc0e0bad"
    sha256               arm64_sequoia:     "ac3cd2a2a54842864a752a177b8b9c0e6da671e28bf4e66a1b0fa119bf09bc88"
    sha256 cellar: :any, arm64_linux:       "24e80b05cd6f8e515f0bec90b81d94fd54c2de901c12cd0bff4e847354b57d2b"
    sha256 cellar: :any, x86_64_linux:      "0ca777b2c7023787d26faea9fc3eeb4d033a411603b8974c9f9ee39ed8af39ea"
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
