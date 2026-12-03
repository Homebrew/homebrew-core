class Wangle < Formula
  desc "Modular, composable client/server abstractions framework"
  homepage "https://github.com/meta/wangle"
  url "https://github.com/meta/wangle/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "ff5bbf55038a84c276a9784bf93885b405fe57eccf006cc4d9a0e2ca6216056d"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/wangle.git", branch: "main"

  bottle do
    manifest_sha256 "f1e48251a3a8f97bcfa3612d70ea346c8ee15d24de33e8136be73138e484f437"
    sha256 cellar: :any, arm64_golden_gate: "c47b08364c9cb5d57e65a5c3829b4d8e90739d34816a79a7fe130a771b3e4702"
    sha256 cellar: :any, arm64_tahoe:       "238e7b3def4476efa14905aa1505824acd950fc70f8794b96cfaf21bf0e06dcf"
    sha256 cellar: :any, arm64_sequoia:     "f6a6a0f81521c4e78dd4f751f28d32abd64df6869808ea1209638224fb2b593c"
    sha256 cellar: :any, arm64_linux:       "89cfbf1539036822f9064514ca3b2bd243efc3c2db273906d5d4f060eeaad8a1"
    sha256 cellar: :any, x86_64_linux:      "c1f5948def6cf90a3f90618b006daf5575327b76922dff29367033e0a76b7422"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "libevent" => :build
  depends_on "fizz"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"
  depends_on "openssl@4"

  allow_network_access! :test

  def install
    args = ["-DBUILD_TESTS=OFF"]
    # Prevent indirect linkage with boost, libsodium, snappy and xz
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", "wangle", "-B", "build/shared", "-DBUILD_SHARED_LIBS=ON", *args, *std_cmake_args
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", "wangle", "-B", "build/static", "-DBUILD_SHARED_LIBS=OFF", *args, *std_cmake_args
    system "cmake", "--build", "build/static"
    lib.install "build/static/lib/libwangle.a"

    pkgshare.install Dir["wangle/example/echo/*.cpp"]
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(Echo LANGUAGES CXX)
      set(CMAKE_CXX_STANDARD 20)

      list(APPEND CMAKE_MODULE_PATH "#{formula_opt_libexec("fizz")}/cmake")
      find_package(gflags REQUIRED)
      find_package(folly CONFIG REQUIRED)
      find_package(fizz CONFIG REQUIRED)
      find_package(wangle CONFIG REQUIRED)

      add_executable(EchoClient #{pkgshare}/EchoClient.cpp)
      target_link_libraries(EchoClient wangle::wangle)
      add_executable(EchoServer #{pkgshare}/EchoServer.cpp)
      target_link_libraries(EchoServer wangle::wangle)
    CMAKE

    ENV.delete "CPATH"
    openssl_prefix = dep("openssl").opt_prefix
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_MODULE_PATH=#{testpath}/cmake",
                    "-DCMAKE_BUILD_RPATH=#{HOMEBREW_PREFIX}/lib",
                    "-DOPENSSL_ROOT_DIR=#{openssl_prefix}", "-Wno-author"
    system "cmake", "--build", "build"

    port = free_port
    spawn testpath/"build/EchoServer", "-port", port.to_s
    sleep 30

    require "pty"
    require "io/console"
    output = ""
    PTY.spawn(testpath/"build/EchoClient", "-host", "127.0.0.1", "-port", port.to_s) do |r, w, pid|
      r.noecho do
        w.write "Hello from Homebrew!\nAnother test line.\n"
        sleep 60
        Process.kill "TERM", pid
        begin
          r.each_line { |line| output += line }
        rescue Errno::EIO
          # GNU/Linux raises EIO when read is done on closed pty
        end
      end
    end
    assert_match("Hello from Homebrew!", output)
    assert_match("Another test line.", output)
  end
end
