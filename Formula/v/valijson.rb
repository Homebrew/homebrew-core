class Valijson < Formula
  desc "Header-only C++ library for JSON Schema validation"
  homepage "https://github.com/tristanpenman/valijson"
  url "https://github.com/tristanpenman/valijson/archive/refs/tags/v1.1.6.tar.gz"
  sha256 "9e1c810dff99fb856a1355ba01e827e14598a2faf058335de6b528060ba93e2c"
  license "BSD-2-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "cccec3b9dbc76aefd9cd1b009a4fbfbbf1875aec0468e9f35d9f0697e17daffe"
    sha256 cellar: :any_skip_relocation, all: "84e569d6413d91d1aeebff9973ad4d520b801a03a495e270524ac8294deecc08"
  end

  depends_on "cmake" => :build

  depends_on "jsoncpp" => :test

  deny_network_access!
  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <valijson/schema.hpp>
      #include <valijson/adapters/jsoncpp_adapter.hpp>
      #include <valijson/utils/jsoncpp_utils.hpp>

      int main (void) { std::cout << "Hello world"; }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17", "-L#{formula_opt_lib("jsoncpp")}", "-ljsoncpp", "-o", "test"
    system "./test"
  end
end
