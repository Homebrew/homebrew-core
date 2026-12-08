class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.18.0.tar.gz"
  sha256 "5768b3ac14b9b033891771d48d78fdb399860672cb864a937c5a1050068ab72c"
  license "BSD-3-Clause"
  revision 1

  bottle do
    manifest_sha256 "c7f178f1c81fafd375efa290a0079e64d16c483c46e56ce67c2a9bd028853faa"
    sha256 cellar: :any, arm64_golden_gate: "4b4a0ffc260c5d262b2e467556a85fdb8bd70aebd7865862f6a6f96aad346667"
    sha256 cellar: :any, arm64_tahoe:       "d0dc75b125ffb218f319bf9afc706618a0de5c40b5a5073b44e6094288416c4a"
    sha256 cellar: :any, arm64_sequoia:     "87424caed3e5d1fcfffaac1f4e018f954fe15027d8df68ca15331f7019b0a8e9"
    sha256 cellar: :any, arm64_linux:       "e773489031d3eca745bb3bcfd2daa12267dd495d7e12a78b99c60e1082adf5ab"
    sha256 cellar: :any, x86_64_linux:      "e5e35ddb7f335adccf207236ae356f501a6485d8fe281967c0ea48f2de0ae311"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "capnp"
  depends_on "fmt"
  depends_on "leveldb"
  depends_on "lua"
  depends_on "marisa"
  depends_on "opencc"
  depends_on "spdlog"
  depends_on "yaml-cpp"

  resource "lua" do
    url "https://github.com/hchunhui/librime-lua/archive/40a921789af817afbd8691a2f2a08b63812f1cc0.tar.gz"
    sha256 "1b44cffcb1770d476089b0aa57a8d564f8bb7f67bfcffd14c17898276de5aee3"
  end

  resource "octagram" do
    url "https://github.com/lotem/librime-octagram/archive/57d18b9f58e5284bd891d559f6bdd16cf60341e9.tar.gz"
    sha256 "7b9c77bcf17566b64204791b72cdb1b4471e22efec5eef9b79ca764ab99a1576"
  end

  resource "predict" do
    url "https://github.com/rime/librime-predict/archive/920bd41ebf6f9bf6855d14fbe80212e54e749791.tar.gz"
    sha256 "38b2f32254e1a35ac04dba376bc8999915c8fbdb35be489bffdf09079983400c"
  end

  resource "proto" do
    url "https://github.com/lotem/librime-proto/archive/657a923cd4c333e681dc943e6894e6f6d42d25b4.tar.gz"
    sha256 "69af91b1941781be6eeceb2dbdc6c0860e279c4cf8ab76509802abbc5c0eb7b3"
  end

  deny_network_access!

  def install
    resources.each do |r|
      r.stage buildpath/"plugins"/r.name
    end

    plugins_rpath = rpath(source: lib/"rime-plugins")
    args = %W[
      -DBUILD_MERGED_PLUGINS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath};#{plugins_rpath}
      -DENABLE_EXTERNAL_PLUGINS=ON
      -DBUILD_TEST=OFF
      -DCMAKE_PROJECT_INCLUDE=#{formula_opt_lib("spdlog")}/cmake/spdlog/spdlogConfig.cmake
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "rime_api.h"

      int main(void)
      {
        RIME_STRUCT(RimeTraits, rime_traits);
        return 0;
      }
    CPP

    system ENV.cc, "./test.cpp", "-o", "test"
    system testpath/"test"
  end
end
