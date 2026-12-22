class Wangle < Formula
  desc "Modular, composable client/server abstractions framework"
  homepage "https://github.com/meta/wangle"
  url "https://github.com/meta/wangle/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "dbc49f9d70dbfa3d5092433052729acbdd177ec3f31f6e66d628a7c8c39c8f08"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/wangle.git", branch: "main"

  bottle do
    manifest_sha256 "920e7073dd1d092cabc55a01290e9d15a1f3b3768de7671a33beeb485ac263bd"
    sha256 cellar: :any, arm64_golden_gate: "e23cf9969cbf8232017e6ea58f0fe3249081042860e36d456824b29d4f472ff1"
    sha256 cellar: :any, arm64_tahoe:       "6c8b8fbe63e58738e004babb962ddaff6bc48a24e31a30367f6e8510a776a03d"
    sha256 cellar: :any, arm64_sequoia:     "466979b15675ee0a3f5ff16d704f344fa44fd08adef164eb54bc01bf82d352e8"
    sha256 cellar: :any, arm64_linux:       "aec555f8df21dc0697f3890b85b3eb57c29ec02e1e9234d7420a74b7a1400aa1"
    sha256 cellar: :any, x86_64_linux:      "1d6ede3714fa220508d785d3e4efde0107ea21ca2e3f04166f0ea754bf665a4e"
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
