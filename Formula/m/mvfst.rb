class Mvfst < Formula
  desc "QUIC transport protocol implementation"
  homepage "https://github.com/meta/mvfst"
  url "https://github.com/meta/mvfst/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "da0e6f6daf582f815c7df37b5bc4eb60fcd953e1b8f01a9f77d7e1b85dfb256d"
  license "MIT"
  compatibility_version 1
  head "https://github.com/meta/mvfst.git", branch: "main"

  bottle do
    manifest_sha256 "62d9119b92f7c036964aa6b5f61ef223079b3b3d3ca4f4439a58ba07dac9a964"
    sha256 cellar: :any, arm64_golden_gate: "8dc1e31caf53b3f214451404249da1b8fb5618ad321007fd4ff554581135428a"
    sha256 cellar: :any, arm64_tahoe:       "a90b9bc243668cfd25c340f460562077541ce9bbd557f262e82f03efc15b16f7"
    sha256 cellar: :any, arm64_sequoia:     "99d6ac1ec015a79657d8e1aea3d9cd84805be0582896b044fb6d95c69e8084c1"
    sha256 cellar: :any, arm64_linux:       "9e3cc6adb921a469bf6e47928462ba62aac4f1a3185c3bff165b9f84608570d1"
    sha256 cellar: :any, x86_64_linux:      "816462896c1f13035d87d1f7deb031da3bcc591a1db9b258a95a9d6a3713f7b7"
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
