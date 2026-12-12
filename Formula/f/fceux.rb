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
    manifest_sha256 "65e78f1013201766d4f074e1aa32b1386c79fc370d0f328e72627140f7f3450a"
    sha256 cellar: :any, arm64_golden_gate: "aa60849d5123d146642c6be3a28640f71d81aa16399140bdc5d9f40b7e0e2d43"
    sha256 cellar: :any, arm64_tahoe:       "2f30f5585a422bd262f15414ec193c245d1c2f4605af4b612a6b8c1d5675d313"
    sha256 cellar: :any, arm64_sequoia:     "262167890803f7de09bff8fdca2f3e01bfd43b169d3c99b3e893963b0eb433dc"
    sha256               arm64_linux:       "a5759686608b2c85c9b144f1d1f4d89d6ac34efb6c64d50d5cb1f4512514923b"
    sha256               x86_64_linux:      "23d22fb2639785aa6d1998efe6c0ecb1c3402d72874ad5b08773a9281b19fd0a"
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
