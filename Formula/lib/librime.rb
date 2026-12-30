class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.19.1.tar.gz"
  sha256 "50358ceab6400d8371af18bf84d0c2c27553d72787eeb83a713694e5f21feafe"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "947935cea3519382e57027168174cd5d7432a88da1055c6a1670d52740660d88"
    sha256 cellar: :any, arm64_golden_gate: "1347576f10e1d08652016d41e1200fdc90c1ce92ea489822d7281767734eb194"
    sha256 cellar: :any, arm64_tahoe:       "184170ffa509e39ac9c4ae033e5c3fa561e5e5f18856ef7f1971ba14a9d7b806"
    sha256 cellar: :any, arm64_sequoia:     "ecc2ed5d6ecd7719f46377511dd5578eaea32206171eb511f705b34bc7f8a742"
    sha256 cellar: :any, arm64_linux:       "e97b0c5ab617c5bb282675f421799f9f6b870719f11dc2d6668368b5ed09dddc"
    sha256 cellar: :any, x86_64_linux:      "adf26b6e74810122290e5e51804a7de7b74828c3b58443b3026ad5fe6f21339b"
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
