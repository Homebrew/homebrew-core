class WebsocketppCpprest < Formula
  desc "Long-term support fork of WebSocket++, a cross platform header only C++ library"
  homepage "https://www.zaphoyd.com/projects/websocketpp"
  url "https://github.com/cpprest-lts/websocketpp/archive/refs/tags/0.8.4+cpprest-lts.tar.gz"
  sha256 "ebb7c81427216247b7fdfeca47512d2a3f7ee6165cc4d3b28045533da6236251"
  license "BSD-3-Clause"

  depends_on "cmake" => :build
  depends_on "asio"

  allow_network_access!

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
