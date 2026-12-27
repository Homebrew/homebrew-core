class Ppsspp < Formula
  desc "PlayStation Portable emulator"
  homepage "https://ppsspp.org/"
  url "https://github.com/hrydgard/ppsspp/releases/download/v2.0.2/ppsspp-2.0.2.tar.xz"
  sha256 "e3d26045861453796908c3319fef7e2ffd55ebe8af269b8dfc903f1206849462"
  license all_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  head "https://github.com/hrydgard/ppsspp.git", branch: "master"

  bottle do
    manifest_sha256 "bb96eedcdb35ec8e61ff0243f2570a6eefe7e36ac8dc030c92f9175034b35d7a"
    sha256 arm64_golden_gate: "1f6d35227e2ede99dc283545718f82dc632a2cbeb948099f9e19cbb9e6fafabe"
    sha256 arm64_tahoe:       "c93bc9d7c6788626daaa80b396a2e2b7fc1c18196ee5cfa7ac979c632e7fdae1"
    sha256 arm64_sequoia:     "bf7e5f10b963883c53109a9aad33f962bdccec845116736c919ecca83c152052"
    sha256 arm64_linux:       "f7aa114c1acfbc3749d95b57cfb95011c419caffeb6ad127947f6292b7ee7da8"
    sha256 x86_64_linux:      "5f1eb9dc5ea7228c5303d93a7f70fda6c0f2ca81b5cadcb1266f0d5469c65068"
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
