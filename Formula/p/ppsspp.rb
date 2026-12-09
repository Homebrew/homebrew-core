class Ppsspp < Formula
  desc "PlayStation Portable emulator"
  homepage "https://ppsspp.org/"
  url "https://github.com/hrydgard/ppsspp/releases/download/v2.0/ppsspp-2.0.tar.xz"
  sha256 "c0950f209c62284e7c2429d8668a42ab0c3d2a65c9402440a76475499d40d2da"
  license all_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  head "https://github.com/hrydgard/ppsspp.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "8f61aac6bbfa967dd7dca90eecfbb47a9f4b27db0710fb19568606e0c70d9d8b"
    sha256 cellar: :any, arm64_golden_gate: "d57e2b00b58fe3b87e3ca67239c1667b3acfb6c55fe7ba67204ba278b98e064b"
    sha256 cellar: :any, arm64_tahoe:       "822fe417a8375d4e2c0e5198051f96ca6f26f1f76860eacf3b0646d7fe3b7d31"
    sha256 cellar: :any, arm64_sequoia:     "50582846511f08c2de05611b5ccb9d3c1bb150eadfa995045edf6263df1ffc87"
    sha256 cellar: :any, arm64_sonoma:      "e066b15fbd67a5e0f5bb5bd963303dc43330e0ee9664765e1c848485e8af9846"
    sha256 cellar: :any, sonoma:            "5587c7e40e5fec600c02ca548623abe932dc17ba8efa8ae8468a4558b8278234"
    sha256               arm64_linux:       "f11a8d5c8bffecf29232b54df2ef0673950535742ca3de334563e6d2c3655986"
    sha256               x86_64_linux:      "2b2a7269d65268764f50754131d9d74cd080d417e57fc4efa70d2e5f5eafc7dd"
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
