class Mvfst < Formula
  desc "QUIC transport protocol implementation"
  homepage "https://github.com/meta/mvfst"
  url "https://github.com/meta/mvfst/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "2c0ab3337500e5bdbf817ea290acaa6ab3d509db264fdc3713175f154589d92a"
  license "MIT"
  compatibility_version 1
  head "https://github.com/meta/mvfst.git", branch: "main"

  bottle do
    manifest_sha256 "b5cc5732ac7b82ab74fbbc4e1e2a5f6c511a44fb12fe8510f66da6eed873cec3"
    sha256 cellar: :any, arm64_golden_gate: "d657ae0296d4e7fd9a3a47db2df75da504fe81d20f0932573188c16f0e8c4fa0"
    sha256 cellar: :any, arm64_tahoe:       "7459e21e39d9e21d2902c319bbc4714919914f96307bdfcabaf9a013eaf03c73"
    sha256 cellar: :any, arm64_sequoia:     "10aff48a1e426af60c2bdb4aecae99d4f51a39e5c877eec6eacd26d656907489"
    sha256 cellar: :any, arm64_linux:       "69c1de4e64f936b6286ba33969bfec1dba233996b456b1460a37eccbf905cc29"
    sha256 cellar: :any, x86_64_linux:      "20dc6952d4b17367e74621f18a99d35fc48653a87814525cc7606008729fb46a"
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
