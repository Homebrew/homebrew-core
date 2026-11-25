class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.18.0.tar.gz"
  sha256 "5768b3ac14b9b033891771d48d78fdb399860672cb864a937c5a1050068ab72c"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "dec30b99b6e868f2f9d541c573a34f091b9dc0ff49c7827b20a104656a663c42"
    sha256 cellar: :any, arm64_golden_gate: "3a5408ce969148117486efe82d7487cbf83c1f6fe6b75f5a447d990f4094441f"
    sha256 cellar: :any, arm64_tahoe:       "d4324c941332adfbddafc4e74f9f7646a56e2af93b1cda3092166de2cd334ad4"
    sha256 cellar: :any, arm64_sequoia:     "0552191feac3d9b981bd9b46fda577d2ce67bcf13a11113127a287a55b29c34f"
    sha256 cellar: :any, arm64_sonoma:      "93ead5f657d87599c29b33f6057ca5e4a2b8de7fbf4358040c8fe120d7a4b953"
    sha256 cellar: :any, sonoma:            "0d10f6dcf9f2f7a501981d4d1ee2f92a19496995bb8f86a9789a86e15888d0dc"
    sha256 cellar: :any, arm64_linux:       "6ada8b1343be7c24aa578f49e98e2573b06cd802cfd16dd866a51ed17b131368"
    sha256 cellar: :any, x86_64_linux:      "b9de1ea3a99016ca959931344b9357a5c62b0a9d163bf033474cc88cf06e553e"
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
