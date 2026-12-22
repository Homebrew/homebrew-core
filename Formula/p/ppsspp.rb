class Ppsspp < Formula
  desc "PlayStation Portable emulator"
  homepage "https://ppsspp.org/"
  url "https://github.com/hrydgard/ppsspp/releases/download/v2.0.1/ppsspp-2.0.1.tar.xz"
  sha256 "a06ddc7820e0a411bfd55eef87a2a9d5508a1d01aec70b4825e361fc87b0e196"
  license all_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  head "https://github.com/hrydgard/ppsspp.git", branch: "master"

  bottle do
    manifest_sha256 "c0a86baa4f29db8f156f3934d7d3f31d6db89192961088816c3255d3c9b769e2"
    sha256 arm64_golden_gate: "bbc7494317c71c511319ac0c7dcc8a7dff851b9384852158b077b7686f14a3f6"
    sha256 arm64_tahoe:       "b02111d483e6a717c7e00b190e362e05b090ce4cdc7d34e669ae44526d794729"
    sha256 arm64_sequoia:     "16061f83dd470503e61201ae7707307515cffde0678e5b612f3599274ea601e1"
    sha256 arm64_linux:       "5dbb9058d120f8e47fea6bb1b739cb185bf0fc42e5d4d5e3fd72f76a0ecd5965"
    sha256 x86_64_linux:      "c9a6f1d8283a11cd0dce61e5e5e95090fa3bcdc6078d2e1a5024423881887176"
  end

  depends_on "cmake" => :build
  depends_on "freetype" => :build
  depends_on "pkgconf" => :build
  depends_on "rapidjson" => :build

  depends_on "libpng"
  depends_on "libzip"
  depends_on "miniupnpc"
  depends_on "sdl3"
  depends_on "snappy"
  depends_on "zstd"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "molten-vk"
  end

  on_linux do
    depends_on "fontconfig"
    depends_on "glew"
    depends_on "mesa"
    depends_on "sdl3_ttf"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Avoid bundled libpng on macOS
    inreplace "CMakeLists.txt", "set(USE_SYSTEM_LIBPNG OFF)", "set(USE_SYSTEM_LIBPNG ON)"

    # Xcode 26 `actool` crashes on macOS 15 when compiling the macOS 26 Icon Composer app icon
    inreplace "CMakeLists.txt", "CMAKE_MATCH_1 GREATER_EQUAL 26", "FALSE" if OS.mac? && MacOS.version < :tahoe

    # Remove prebuilt SDL. We add an empty directory so build doesn't fail
    rm_r "SDL/macOS"
    (buildpath/"SDL/macOS/SDL3.framework").mkpath

    # Replace bundled MoltenVK dylib with symlink to Homebrew-managed dylib
    vulkan_frameworks = buildpath/"ext/vulkan/macOS/Frameworks"
    vulkan_frameworks.install_symlink formula_opt_lib("molten-vk")/"libMoltenVK.dylib"

    # Build PPSSPP-bundled ffmpeg from source. Changes in more recent
    # versions in ffmpeg make it unsuitable for use with PPSSPP, so
    # upstream ships a modified version of ffmpeg 3.
    # See https://github.com/Homebrew/homebrew-core/issues/84737.
    args = %w[
      -DUSE_SYSTEM_FREETYPE=ON
      -DUSE_SYSTEM_LIBZIP=ON
      -DUSE_SYSTEM_SNAPPY=ON
      -DUSE_SYSTEM_LIBPNG=ON
      -DUSE_SYSTEM_RAPIDJSON=ON
      -DUSE_SYSTEM_ZSTD=ON
      -DUSE_SYSTEM_MINIUPNPC=ON
      -DUSE_WAYLAND_WSI=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"

    if OS.mac?
      prefix.install "build/PPSSPPSDL.app"
      bin.write_exec_script prefix/"PPSSPPSDL.app/Contents/MacOS/PPSSPPSDL"

      # Replace app bundles with symlinks to allow dependencies to be updated
      app_frameworks = prefix/"PPSSPPSDL.app/Contents/Frameworks"
      ln_sf (formula_opt_lib("molten-vk")/"libMoltenVK.dylib").relative_path_from(app_frameworks), app_frameworks
    else
      system "cmake", "--install", "build"
    end

    bin.install_symlink "PPSSPPSDL" => "ppsspp"
  end

  test do
    system bin/"ppsspp", "--version"
    if OS.mac?
      app_frameworks = prefix/"PPSSPPSDL.app/Contents/Frameworks"
      assert_path_exists app_frameworks/"libMoltenVK.dylib", "Broken linkage with `molten-vk`"
    end
  end
end
