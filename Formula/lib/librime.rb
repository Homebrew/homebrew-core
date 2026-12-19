class Librime < Formula
  desc "Rime Input Method Engine"
  homepage "https://rime.im"
  url "https://github.com/rime/librime/archive/refs/tags/1.19.0.tar.gz"
  sha256 "33c4c23139bcd3abe67bdd1c1ca42e82762ab63e0c8a40a4b1338ed03ab1810d"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "5debd599bd6f9997a5143365507e2ad3fc1ae60f576e5f3ff2dbfada0bec6647"
    sha256 cellar: :any, arm64_golden_gate: "d73891a549fb029310e169a5fb073a8ce41ebbd833223c696663671aaa8da9f7"
    sha256 cellar: :any, arm64_tahoe:       "1d75f727a62f250576b3aed742729d3c758a468dc387fb654bd4321cdadcbbf9"
    sha256 cellar: :any, arm64_sequoia:     "058bb39687b65c19b15ec245b10296b99f5e4a9802e63b679c88ead36510dfb8"
    sha256 cellar: :any, arm64_linux:       "e93d68b34d659705f56d26f29e15ad9ffc9b7b7a9359b27de7d7d9e6f932c9d8"
    sha256 cellar: :any, x86_64_linux:      "cc09d2e2043dee9804784e27d0778b38babc86502513fb3788ef1cf1e76d2628"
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
