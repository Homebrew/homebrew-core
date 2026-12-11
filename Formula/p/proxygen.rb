class Proxygen < Formula
  desc "Collection of C++ HTTP libraries"
  homepage "https://github.com/meta/proxygen"
  url "https://github.com/meta/proxygen/releases/download/v2026.12.07.00/proxygen-v2026.12.07.00.tar.gz"
  sha256 "b32307d04744fb16e348277adc753a0ec962ab0f2be1ff65902f4d0c2e4eccc1"
  license "BSD-3-Clause"
  head "https://github.com/meta/proxygen.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2aeec0aa99d1fc7baf3a64c9479255c3c7f76524202f92324480b5f6c8fd34e1"
    sha256 cellar: :any, arm64_golden_gate: "490b05f964be7b963fa23184b28853051ddb6fa5697cdc2195cd7fe0cb5e38c4"
    sha256 cellar: :any, arm64_tahoe:       "ff35892be7b3ee7ba55d2df6bf6abfad7b18504526cba9aa21c6c7187675859e"
    sha256 cellar: :any, arm64_sequoia:     "303b2e4abf420e0e9f7a7037b7bfd6ce63b60a9443d82fb7fabfc3d1f2be747d"
    sha256 cellar: :any, arm64_linux:       "6c5311530ca4dc56f0c6a5b57aed03f15b514f9751ed42a6b3029b5a320250dc"
    sha256 cellar: :any, x86_64_linux:      "37214822a9e737d50f4602efab048f1bd5b98deea0c22eb637a28a1cc0b7f5f6"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "c-ares"
  depends_on "fizz"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"
  depends_on "mvfst"
  depends_on "openssl@4"
  depends_on "wangle"
  depends_on "zstd"

  uses_from_macos "gperf" => :build
  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "hq", because: "both install `hq` binaries"

  allow_network_access! :test

  def install
    # FIXME: shared libraries are currently broken
    # Issue ref: https://github.com/meta/proxygen/issues/599
    args = ["-DBUILD_SHARED_LIBS=OFF", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    if OS.mac?
      args += [
        "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs",
        "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs",
      ]
    end

    system "cmake", "-S", ".", "-B", "_build", *args, *std_cmake_args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
  end

  test do
    port = free_port
    with_test_process(bin/"proxygen_echo", "--http_port", port.to_s) do
      sleep 30
      system "curl", "-v", "http://localhost:#{port}"
    end
  end
end
