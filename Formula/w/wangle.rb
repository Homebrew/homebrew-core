class Wangle < Formula
  desc "Modular, composable client/server abstractions framework"
  homepage "https://github.com/meta/wangle"
  url "https://github.com/meta/wangle/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "e9c639c3d63a4132a9757e416e2bf704f632d61f5573848b0ba42a3aa16c6355"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/wangle.git", branch: "main"

  bottle do
    manifest_sha256 "c9da2f54470e49d682658ef707b591c9c40224526fcf467394164fe08352ce4e"
    sha256 cellar: :any, arm64_golden_gate: "b6e15c05434684a3771ec46df649e1594e1d36a7c2ec50c373f2d64d14068d12"
    sha256 cellar: :any, arm64_tahoe:       "99bf991206159bfa3f8352a60cfcc0ca5d4de1cacc00d857b277a3db08ff88ad"
    sha256 cellar: :any, arm64_sequoia:     "1b3c9d105590831ca12877401ca17005a8fc720e0bfc6a16ae804b849dd73325"
    sha256 cellar: :any, arm64_linux:       "02fef0f85a21c120e76b41a502d8abdcebebc265d9cc445d93da61e9657e1d82"
    sha256 cellar: :any, x86_64_linux:      "b2437b77b92e58764ac0f56b915135317d02d96140692ccfafa8d02baeb0030e"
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
