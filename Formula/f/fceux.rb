class Fceux < Formula
  desc "All-in-one NES/Famicom Emulator"
  homepage "https://fceux.com/"
  url "https://github.com/TASEmulators/fceux.git",
      tag:      "v2.8.1",
      revision: "96a1db9b98e553a8514a1d63c1bcf8ae8bb7c1e8"
  license all_of: [
    "GPL-2.0-or-later",
    "LGPL-2.1-or-later", # src/drivers/common/{hq2x.cpp,nes_ntsc*}
    "MIT", # src/emufile*, src/drivers/Qt/TasEditor/, src/lua/
  ]
  revision 1
  head "https://github.com/TASEmulators/fceux.git", branch: "master"

  bottle do
    manifest_sha256 "1d4f18f6759b32eef9bf4b7a59f6108e1beb1aee31cdd059ad3a62ae398d0c99"
    sha256 cellar: :any, arm64_golden_gate: "3300d1a04a07a662199cdee5adc4c2d94eea0a1be6045a5d6ed671db7b66fec6"
    sha256 cellar: :any, arm64_tahoe:       "6a88a953f2561489dba9b2d2f111733d7324267001cc5dedcf02d167402414c7"
    sha256 cellar: :any, arm64_sequoia:     "d0fae9fd6741620f1a0763bc6beef4a1fb75cf74d31ace6c020e951ab401d581"
    sha256               arm64_linux:       "f703177a02dc97f888e3f27325e159fc0f0e011f41a077c3151a94783411d204"
    sha256               x86_64_linux:      "d181ac15435de3daf2ae7a8fc72241260688af39a0e74d36b953bd3dbbfd4160"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "ffmpeg"
  depends_on "libarchive"
  depends_on "minizip"
  depends_on "qtbase"
  depends_on "sdl2-compat"
  depends_on "x264"
  depends_on "x265"

  on_linux do
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  # x265 4.4 `PicStruct` enumerators clash with x264's `pic_struct_e`
  # Issue ref: https://github.com/Multicorewareinc/x265/issues/1082
  patch :DATA

  deny_network_access!

  def install
    args = ["-DQT6=ON"]
    args << "-DPUBLIC_RELEASE=1" if build.stable?
    system "cmake", "-S", ".", "-B", ".", *args, *std_cmake_args
    system "cmake", "--build", "."
    if OS.mac?
      cp "src/auxlib.lua", "output/luaScripts"
      bin.install "src/fceux.app/Contents/MacOS/fceux"
      pkgshare.install "output/luaScripts", "output/palettes", "output/tools"
    else
      system "cmake", "--install", "."
    end
    bin.env_script_all_files libexec, LUA_PATH: "#{pkgshare}/luaScripts/?.lua"
  end

  test do
    # Set QT_QPA_PLATFORM to minimal to avoid error:
    # "This application failed to start because no Qt platform plugin could be initialized."
    ENV["QT_QPA_PLATFORM"] = "minimal" if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    system bin/"fceux", "--help"
  end
end

__END__
--- a/src/drivers/Qt/AviRecord.cpp
+++ b/src/drivers/Qt/AviRecord.cpp
@@ -52,7 +52,18 @@
 #include "x264.h"
 #endif
 #ifdef _USE_X265
+// x265 4.4 PicStruct enumerators clash with x264.h pic_struct_e
+#define PIC_STRUCT_AUTO x265_PIC_STRUCT_AUTO
+#define PIC_STRUCT_TOP_BOTTOM x265_PIC_STRUCT_TOP_BOTTOM
+#define PIC_STRUCT_BOTTOM_TOP x265_PIC_STRUCT_BOTTOM_TOP
+#define PIC_STRUCT_TOP_BOTTOM_TOP x265_PIC_STRUCT_TOP_BOTTOM_TOP
+#define PIC_STRUCT_BOTTOM_TOP_BOTTOM x265_PIC_STRUCT_BOTTOM_TOP_BOTTOM
 #include "x265.h"
+#undef PIC_STRUCT_AUTO
+#undef PIC_STRUCT_TOP_BOTTOM
+#undef PIC_STRUCT_BOTTOM_TOP
+#undef PIC_STRUCT_TOP_BOTTOM_TOP
+#undef PIC_STRUCT_BOTTOM_TOP_BOTTOM
 #endif
 #ifdef _USE_LIBAV
 #ifdef __cplusplus
