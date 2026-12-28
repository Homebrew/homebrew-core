class Proxygen < Formula
  desc "Collection of C++ HTTP libraries"
  homepage "https://github.com/meta/proxygen"
  url "https://github.com/meta/proxygen/releases/download/v2026.12.14.00/proxygen-v2026.12.14.00.tar.gz"
  sha256 "03bd7e8b3f3ffeddbbc7771ac53a9e29a31fac851f6d690034bece05d2f01f64"
  license "BSD-3-Clause"
  head "https://github.com/meta/proxygen.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ba0ec083fd9e72285bbf1c455dc70900651742ca99be7662c28111297fb76b77"
    sha256 cellar: :any, arm64_golden_gate: "53ce396c20d1e9d95c0420d7ac27be09b679cf6db22cd05c6cd1aa9b61e68fd2"
    sha256 cellar: :any, arm64_tahoe:       "3a14bd1e21dd937981cb95026ef5930272b728e1a5a304e5ba0cd723f0849d7d"
    sha256 cellar: :any, arm64_sequoia:     "50b90bb1ce3607c7abeb435d43fc12808cc5df0c476e10ac7d77085533e0a46a"
    sha256 cellar: :any, arm64_linux:       "71c7c2e05ed86de2aace802449ad9ce70eb9f60b563e72f9b149fb5e6adc8855"
    sha256 cellar: :any, x86_64_linux:      "87d4e5f6be4a7eccf0fd364077db842877af5e6031717f20fa2559483681f24b"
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
