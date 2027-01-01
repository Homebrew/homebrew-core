class Pokerstove < Formula
  desc "Poker evaluation and enumeration software"
  homepage "https://github.com/andrewprock/pokerstove"
  url "https://github.com/andrewprock/pokerstove/archive/refs/tags/v1.1.tar.gz"
  sha256 "ee263f579846b95df51cf3a4b6beeb2ea5ea0450ce7f1c8d87ed6dd77b377220"
  license "BSD-3-Clause"
  revision 9

  bottle do
    manifest_sha256 "02e6ffed2307804c556b446c212704ad0697de1fc925e7329065b2770ac423b9"
    sha256 cellar: :any, arm64_golden_gate: "a7422cbdd823cc32092bbc394fee58665b3b0ed7dde1e0df969b875acbb0659b"
    sha256 cellar: :any, arm64_tahoe:       "774529b3f62f7f9edda8c62bbe0205b4f7459716c2dd9350db0a17a99eefc334"
    sha256 cellar: :any, arm64_sequoia:     "76c23d04cf2c9c3d40065761d6179d7fdd4ad4d342d7c9389ea4a65276430e6b"
    sha256 cellar: :any, arm64_linux:       "2184562718f4978d74dcb6838dbbb167b205bccc6747a2911209d83bf13f5493"
    sha256 cellar: :any, x86_64_linux:      "5aeeae48eb0a373f9b2ee91fce864ca6e8e6fd7a52ef678329989421058ecd48"
  end

  depends_on "cmake" => :build
  depends_on "googletest" => :build
  depends_on "boost"

  # Backport commit to build with CMake 4
  patch do
    url "https://github.com/andrewprock/pokerstove/commit/8ca71960b3ee68bf7cbc419d5aee2065276054bb.patch?full_index=1"
    sha256 "379461a6e3258ebf9803ff4a52020d027a745e1676d7aee865f5dd035c51c6e9"
    type :backport
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_CXX_STANDARD=14", *std_cmake_args
    system "cmake", "--build", "build"
    prefix.install "build/bin"
  end

  test do
    system bin/"peval_tests"
  end
end
