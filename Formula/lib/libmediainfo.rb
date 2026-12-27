class Libmediainfo < Formula
  desc "Shared library for mediainfo"
  homepage "https://mediaarea.net/en/MediaInfo"
  url "https://mediaarea.net/download/source/libmediainfo/26.12/libmediainfo_26.12.tar.xz"
  sha256 "9d240c8b55fa5581eab8ef7422dfa60d380c55f2503c793fb453bb6b2a88413a"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/MediaArea/MediaInfoLib.git", branch: "master"

  livecheck do
    url "https://mediaarea.net/en/MediaInfo/Download/Source"
    regex(/href=.*?libmediainfo[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "1bf8f5d1e41dec5bae6a4ae2198a9daf46a4e01dd1e5b40bd033cfd6284ad568"
    sha256               arm64_golden_gate: "06f216c6a136b931663444651385f2ec350bf5ca1c6ac4a31e4614535f18b249"
    sha256               arm64_tahoe:       "74737947dad21c088edbe2b70ce5cf3e27e913f7f6de482d298c403ff91813eb"
    sha256               arm64_sequoia:     "7d8363738f806c5331567d1a3715fa122094178a4244ed0ae2f6ee4de884660f"
    sha256 cellar: :any, arm64_linux:       "4dc5cf50f224e5cd90121d46dc89b3c7f3c9c728ff983f6a60c289ff311896cd"
    sha256 cellar: :any, x86_64_linux:      "0f89c7544be559a90e563363934e1f4e6cb0c0858e742adea4c366723164a049"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "brotli"
  depends_on "libmms"
  depends_on "libzen"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # These files used to be distributed as part of the media-info formula
  link_overwrite "include/MediaInfo/*"
  link_overwrite "include/MediaInfoDLL/*"
  link_overwrite "lib/pkgconfig/libmediainfo.pc"
  link_overwrite "lib/libmediainfo.*"

  deny_network_access!

  def install
    system "cmake", "-S", "Project/CMake", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #define _UNICODE
      #include <iostream>
      #include <string>
      #include <filesystem>
      #include <MediaInfo/MediaInfo.h>

      int main(int argc, char* argv[]) {
          std::wstring file_path = std::filesystem::path(argv[1]).wstring();

          MediaInfoLib::MediaInfo media_info;
          size_t open_result = media_info.Open(file_path);
          std::wstring result;

          // Get information about audio streams.
          size_t audio_streams = media_info.Count_Get(MediaInfoLib::stream_t::Stream_Audio);
          for (size_t i = 0; i < audio_streams; ++i) {
              result = media_info.Get(MediaInfoLib::stream_t::Stream_Audio, i, L"Format");
              if (result == L"AAC") {
                  std::cout << "The file contains an audio stream in the m4a (AAC) format." << "\\n";
                  media_info.Close();
                  return 0;
              }
          }

          media_info.Close();
          return 1;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cc", "-I#{include}", "-L#{lib}", "-lmediainfo", "-o", "test"
    system "./test", test_fixtures("test.m4a")
  end
end
