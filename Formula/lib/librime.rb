class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.19.2.tar.gz"
  sha256 "381c05af19b7693a52b5cb18e1180461ecc7a09b7ce64ea8b50707ce311672a6"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "1dbc32bd4bbc97ffe1258f8156e1fd8c7743a37fbaaabb8412423cc6aabd64bf"
    sha256 cellar: :any, arm64_golden_gate: "30657afba67207bd1781e33e0c595833bd1f2317e5d1b56065f5184652756f28"
    sha256 cellar: :any, arm64_tahoe:       "74907459165dcaf0ede21c42230dd53a77c299b37976363015c535a34268ddfc"
    sha256 cellar: :any, arm64_sequoia:     "1f2441ef86496936e01c59a911d61d3a0cd8d143237ba852a6846b3d23278933"
    sha256 cellar: :any, arm64_linux:       "3d833a540430653ff9f645d88fa86bf8ccf1d800c32b24c678d25eeaee1f2cb5"
    sha256 cellar: :any, x86_64_linux:      "82183cb911a7a81cb33009ce1bfe1e4e26f1950ede0f299504edcef9c4236e54"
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
    url "https://github.com/hchunhui/librime-lua/archive/bebfd62163b108f697b8da9fff39194c5c8892a6.tar.gz"
    version "bebfd62163b108f697b8da9fff39194c5c8892a6"
    sha256 "e7f3548ff92a7b4b0effd78899f4b8e38b5561b94343f3a320c73997cdd059b2"

    livecheck do
      url "https://api.github.com/repos/hchunhui/librime-lua/branches/master"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  resource "octagram" do
    url "https://github.com/lotem/librime-octagram/archive/57d18b9f58e5284bd891d559f6bdd16cf60341e9.tar.gz"
    version "57d18b9f58e5284bd891d559f6bdd16cf60341e9"
    sha256 "7b9c77bcf17566b64204791b72cdb1b4471e22efec5eef9b79ca764ab99a1576"

    livecheck do
      url "https://api.github.com/repos/lotem/librime-octagram/branches/master"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  resource "predict" do
    url "https://github.com/rime/librime-predict/archive/920bd41ebf6f9bf6855d14fbe80212e54e749791.tar.gz"
    version "920bd41ebf6f9bf6855d14fbe80212e54e749791"
    sha256 "38b2f32254e1a35ac04dba376bc8999915c8fbdb35be489bffdf09079983400c"

    livecheck do
      url "https://api.github.com/repos/rime/librime-predict/branches/master"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  resource "proto" do
    url "https://github.com/lotem/librime-proto/archive/657a923cd4c333e681dc943e6894e6f6d42d25b4.tar.gz"
    version "657a923cd4c333e681dc943e6894e6f6d42d25b4"
    sha256 "69af91b1941781be6eeceb2dbdc6c0860e279c4cf8ab76509802abbc5c0eb7b3"

    livecheck do
      url "https://api.github.com/repos/lotem/librime-proto/branches/master"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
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
