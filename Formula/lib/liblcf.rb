class Liblcf < Formula
  desc "Library for RPG Maker 2000/2003 games data"
  homepage "https://easyrpg.org/"
  url "https://easyrpg.org/downloads/player/0.8.2/liblcf-0.8.2.tar.xz"
  sha256 "af7c0c9c17fdaffce183da0bf151a52e5e3b649be85c738bab0aa138b09e1453"
  license "MIT"
  compatibility_version 1
  head "https://github.com/EasyRPG/liblcf.git", branch: "master"

  bottle do
    manifest_sha256 "f38a29f3317998e4b6fe4f01175a422d1887c0537329c9947f96016d57a1c4d4"
    sha256 cellar: :any, arm64_golden_gate: "a0d1517289b556a0771c48ea733a17d34ea0390941028b4c005313cdc05d1961"
    sha256 cellar: :any, arm64_tahoe:       "d05b5c4fbe115fe4e619e5f24d98c9da8e9ed4f9800817bf71a98126b6854e17"
    sha256 cellar: :any, arm64_sequoia:     "e86836b9bcf836f6a6ea605ae11486eff2eb50f0bc955b62229f95741824513b"
    sha256 cellar: :any, arm64_linux:       "51245e82425d072e6dda9cd58a48ddfc17e3ce60292e6831a524f9b0eab24069"
    sha256 cellar: :any, x86_64_linux:      "2aef70d502e33eee12056ec8f8a135376baba3721088973e5048b673ac2f5edf"
  end

  depends_on "cmake" => :build
  depends_on "icu4c@79"
  depends_on "inih"

  uses_from_macos "expat"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DLIBLCF_UPDATE_MIMEDB=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "lcf/lsd/reader.h"
      #include <cassert>

      int main() {
        std::time_t const current = std::time(NULL);
        assert(current == lcf::LSD_Reader::ToUnixTimestamp(lcf::LSD_Reader::ToTDateTime(current)));
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17", "-I#{include}", "-L#{lib}", "-llcf",
      "-o", "test"
    system "./test"
  end
end
