class Mvfst < Formula
  desc "QUIC transport protocol implementation"
  homepage "https://github.com/meta/mvfst"
  url "https://github.com/meta/mvfst/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "e1aa972ad6486bf0c47331b0819df6ff04e7366c657e99e082d48936db0a16c5"
  license "MIT"
  compatibility_version 1
  head "https://github.com/meta/mvfst.git", branch: "main"

  bottle do
    manifest_sha256 "ede86095de06b8ec29f322b64a5321695001918b1b755c332642805c5910d746"
    sha256 cellar: :any, arm64_golden_gate: "488b5fa67baae1d54522aaefbccbbaa470b02c460e5dab873e7e19958047a5fb"
    sha256 cellar: :any, arm64_tahoe:       "98bad1bcac633f64d804595ffcd6b5777d0cc353d004c735a5c8104ca2f17a0b"
    sha256 cellar: :any, arm64_sequoia:     "0cefd1dd525786b28ff0e4373f08183c9c256abd6bc6ccab526920f9c5baf68d"
    sha256 cellar: :any, arm64_linux:       "9893262da35430d767febee89f04ee68deb858fa379e193d3471011752eb9804"
    sha256 cellar: :any, x86_64_linux:      "5868de56ef9d2693e940d082e7fbefb6fd47aff4bafb2c3e3a2ceee3868d2666"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "googletest" => :test
  depends_on "fizz"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"
  depends_on "openssl@4"

  allow_network_access! :test

  def install
    shared_args = ["-DBUILD_SHARED_LIBS=ON", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    shared_args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-undefined,dynamic_lookup -Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "_build", "-DBUILD_TESTS=OFF", *shared_args, *std_cmake_args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
  end

  test do
    ENV.delete "CPATH"
    stable.stage testpath

    (testpath/"CMakeLists.txt").atomic_write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(echo CXX)
      set(CMAKE_CXX_STANDARD 20)

      list(PREPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
      find_package(fizz REQUIRED)
      find_package(gflags REQUIRED)
      find_package(GTest REQUIRED)
      find_package(mvfst REQUIRED)

      add_executable(echo
        quic/samples/echo/main.cpp
        quic/common/test/TestUtils.cpp
        quic/common/test/TestPacketBuilders.cpp
        quic/common/test/TestTransportUtils.cpp
      )
      target_link_libraries(echo mvfst::mvfst fizz::fizz_test_support GTest::gmock)
      target_include_directories(echo PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${OPENSSL_INCLUDE_DIR})
      set_target_properties(echo PROPERTIES BUILD_RPATH "#{lib};#{HOMEBREW_PREFIX}/lib")
    CMAKE

    ENV.append_path "CMAKE_PREFIX_PATH", dep("openssl").opt_prefix
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"

    server_port = free_port
    server_pid = spawn "./build/echo", "--mode", "server",
                                       "--host", "127.0.0.1", "--port", server_port.to_s
    sleep 5

    Open3.popen3(
      "./build/echo", "--mode", "client",
                "--host", "127.0.0.1", "--port", server_port.to_s
    ) do |stdin, _, stderr, w|
      stdin.write "Hello world!\n"
      Timeout.timeout(60) do
        stderr.each do |line|
          break if line.include? "Client received data=echo Hello world!"
        end
      end
      stdin.close
    ensure
      Process.kill "TERM", w.pid
    end
  ensure
    Process.kill "TERM", server_pid
  end
end
