class Ladybug < Formula
  desc "Embedded graph database built for query speed and scalability"
  homepage "https://ladybugdb.com/"
  url "https://github.com/LadybugDB/ladybug/archive/refs/tags/v0.24.1.tar.gz"
  sha256 "86f6f1e0ac73d263f6c3aaa42de88a6a6eceff35109e4f23b7426f3b8dc47679"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "61eabfa9586257102f53d12733fccd930e9abdbe08c6428256376e7c870759e4"
    sha256 cellar: :any, arm64_golden_gate: "b1d4f23bcf7ae7277487c5e3e6b9b45ddc0d69b68e04c63a7bf46f0739e7e3dd"
    sha256 cellar: :any, arm64_tahoe:       "bbb4c09541c7a9015e174a7d15eeb60487a42056070357e177783e9babb11cc7"
    sha256 cellar: :any, arm64_sequoia:     "204f43558391b0f719c0e2403e50abe9481df2677dcc169ec5fe74092a136712"
    sha256 cellar: :any, arm64_linux:       "3016c282298a085832a8fc46113b502ade454f39bc142fcbe6caa9489ef52947"
    sha256 cellar: :any, x86_64_linux:      "ab0cb98fd639c18902628cc6662a4c3fd745379cf7f04dc5117a8bc8d954740f"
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
