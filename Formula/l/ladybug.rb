class Ladybug < Formula
  desc "Embedded graph database built for query speed and scalability"
  homepage "https://ladybugdb.com/"
  url "https://github.com/LadybugDB/ladybug/archive/refs/tags/v0.23.1.tar.gz"
  sha256 "32e5105a49cbd2a4e55e23d0ed0d12bf89019c4d7d3c94f4332fa88d710c1def"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "61eab2e6a975bcbe68d4a96c83b912338777999dbd4bd8c64de7432a71542601"
    sha256 cellar: :any, arm64_golden_gate: "7d1bd9008289ff7edb3979d536a8cf6058243571748cad86c2dd64c68b484cc8"
    sha256 cellar: :any, arm64_tahoe:       "129b0aeb98f4fd797bededc45dd5eed45b623299eb9ccc6a75a4bbbba5343feb"
    sha256 cellar: :any, arm64_sequoia:     "fa8a31703624fae6451624df19c6d4a5ad4525e05263c39f009efc2f2ea10158"
    sha256 cellar: :any, arm64_linux:       "7ac9e84b76d853c31bcebe8765cdbaa1d80b8e9979258c6070cb624f6c21d779"
    sha256 cellar: :any, x86_64_linux:      "f024357fe24f459ba9d14ec8123437f9e75ac149199abfea468167eb71e29df5"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1600
  end

  fails_with :clang do
    build 1600
    cause "Requires C+++20 support for `std::atomic_ref`"
  end

  fails_with :gcc do
    version "12"
    cause "Requires C++20 std::format, https://gcc.gnu.org/gcc-13/changes.html#libstdcxx"
  end

  deny_network_access!

  def install
    # Upstream pins OpenSSL 3 only for their CI `-Werror` and wheel packaging, while the code supports OpenSSL 4
    inreplace "CMakeLists.txt", 'if (NOT CMAKE_MATCH_1 STREQUAL "3")', "if (CMAKE_MATCH_1 LESS 3)"

    args = %W[-DCMAKE_INSTALL_RPATH=#{rpath}]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Remove unwanted headers and libraries for `cppjieba`
    rm_r Dir["{#{include},#{share}}/cppjieba/*"]
  end

  test do
    # Upstream versioning up to patch version, so skip for 4th number in version
    assert_match version.major_minor_patch.to_s, shell_output("#{bin}/lbug --version")

    # Test basic query functionality
    output = pipe_output("#{bin}/lbug -m csv -s", "UNWIND [1, 2, 3, 4, 5] as i return i;")
    assert_match "i", output
    assert_match "1", output
    assert_match "2", output
    assert_match "3", output
    assert_match "4", output
    assert_match "5", output
  end
end
