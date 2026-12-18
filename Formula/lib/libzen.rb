class Libzen < Formula
  desc "Shared library for libmediainfo"
  homepage "https://github.com/MediaArea/ZenLib"
  url "https://mediaarea.net/download/source/libzen/0.4.42/libzen_0.4.42.tar.bz2"
  sha256 "caff4795598ee84004909ffbb4cf8870c9d0858ce8d94400917447ae865442d1"
  license "Zlib"
  compatibility_version 1
  head "https://github.com/MediaArea/ZenLib.git", branch: "master"

  livecheck do
    url "https://mediaarea.net/en/MediaInfo/Download/Source"
    regex(/href=.*?libzen[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f8b2ef84910a05aa18c28127f4371f08d912f17891dd312a0188c1df788c9177"
    sha256 cellar: :any, arm64_golden_gate: "079bda10b8559f2b215a5a71fd969a58fe755cc71cc1c51f639d422c3212517e"
    sha256 cellar: :any, arm64_tahoe:       "5be9914884a60ed2c45a07f79dc4ff9a99fbb4f13e0f615284415907a3b2a5f4"
    sha256 cellar: :any, arm64_sequoia:     "3baf41805b236a918440c7382610830bc9de7ee1bd28e1b53a9a6e4e893ea60c"
    sha256 cellar: :any, arm64_linux:       "63192448e26eb17dac635649892cefe8964ccc9a965b2cd5bde1c6a65ee78ce0"
    sha256 cellar: :any, x86_64_linux:      "1c735eeb14896b1a7d9a43d7aa2b905e21a81021ef135d9cbe3b791857a2316c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  # These files used to be distributed as part of the media-info formula
  link_overwrite "include/ZenLib/*"
  link_overwrite "lib/pkgconfig/libzen.pc"
  link_overwrite "lib/libzen.*"

  deny_network_access!

  def install
    system "cmake", "-S", "Project/CMake", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <ZenLib/Ztring.h>
      #include <iostream>
      int main() {
        ZenLib::Ztring myString = ZenLib::Ztring().From_UTF8("Hello, ZenLib!");
        std::cout << myString.To_UTF8() << std::endl;
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cc", "-I#{include}", "-L#{lib}", "-lzen", "-o", "test"
    system "./test"
  end
end
