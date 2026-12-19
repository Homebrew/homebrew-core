class Websocketpp < Formula
  desc "WebSocket++ is a cross platform header only C++ library"
  homepage "https://github.com/cpprest-lts/websocketpp"
  url "https://github.com/cpprest-lts/websocketpp/archive/refs/tags/0.8.4+cpprest-lts.tar.gz"
  sha256 "ebb7c81427216247b7fdfeca47512d2a3f7ee6165cc4d3b28045533da6236251"
  license "BSD-3-Clause"

  bottle do
    rebuild 2
    manifest_sha256 "64e16f7129d1257bcfdf4302231246fbc77298d818d27a67fe3787cbd025efa8"
    sha256 cellar: :any_skip_relocation, all: "782e6a1f87776d26f0aa59cecb2413a4e1b69291cfe5feadb07614138280ef11"
  end

  depends_on "cmake" => :build
  depends_on "asio"

  allow_network_access! [:build, :test]

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <stdio.h>
      #define ASIO_STANDALONE
      #include <websocketpp/config/asio_no_tls_client.hpp>
      #include <websocketpp/client.hpp>
      typedef websocketpp::client<websocketpp::config::asio_client> client;
      int main(int argc, char ** argv)
      {
        client c;
        try {
          c.init_asio();
          return 0;
        } catch (websocketpp::exception const & e) {
          std::cout << e.what() << std::endl;
          return 1;
        }
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++11", "-pthread", "-o", "test"
    system "./test"
  end
end
