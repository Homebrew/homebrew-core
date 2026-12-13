class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.18.0.tar.gz"
  sha256 "5768b3ac14b9b033891771d48d78fdb399860672cb864a937c5a1050068ab72c"
  license "BSD-3-Clause"
  revision 2

  bottle do
    manifest_sha256 "f726ea2cc5fd3172ef6ad586274f6ad5a6a5885eeb9e0b870b6351e718e7ae1d"
    sha256 cellar: :any, arm64_golden_gate: "1a542cea43d6145714c99c0f6b24b121c79a648db33c56da4bf8c2e903f07b4c"
    sha256 cellar: :any, arm64_tahoe:       "0ea617a3b4369ef2567b4eda731ead8100e11d25b36db4d7f8a02b50365b94f1"
    sha256 cellar: :any, arm64_sequoia:     "3549a50438e8fc65b0e83e453202734758f532786565b746468f4760974f6863"
    sha256 cellar: :any, arm64_linux:       "b55de1cd21c89932a795871fb495c7a0ad56f3f66b71a54048efee014f613313"
    sha256 cellar: :any, x86_64_linux:      "823c59b4d19547f762711f1ce5aa70e57dbee395a2b7f26e8edeea9039254fd1"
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
