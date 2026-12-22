class Ladybug < Formula
  desc "Embedded graph database built for query speed and scalability"
  homepage "https://ladybugdb.com/"
  url "https://github.com/LadybugDB/ladybug/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "eb31483156f1e402df3e8ce4508ba29eadf1436c581acd041a3f026b550d8df7"
  license "MIT"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ed5dee174d8b4c0137dc46547e95c9922d4db99fe4765ae57b4f6778ba592856"
    sha256 cellar: :any, arm64_golden_gate: "88f9e2c77fd5303cbb705ccada6a08eb08a5116ec0943256249250ad3b929f79"
    sha256 cellar: :any, arm64_tahoe:       "47721a266e8107c0cfd84185e1d852efe235279ce8cef1784899de5346be529d"
    sha256 cellar: :any, arm64_sequoia:     "c609680e9701998c3ab895f9e9523a9ae783bd04c9a8b3144082c9d388f8b088"
    sha256 cellar: :any, arm64_linux:       "861950b60c45a7534b4d8bd7d5b2324dfa17f9ee2e3d00a87fb8e087ecbbb553"
    sha256 cellar: :any, x86_64_linux:      "aeea664bdf18eb7950bcba01682f9a2b11fd2409442b50b828fa23984c5ddd8e"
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
