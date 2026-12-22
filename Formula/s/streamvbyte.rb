class Streamvbyte < Formula
  desc "Fast integer compression in C"
  homepage "https://fast-pack.github.io/streamvbyte/"
  url "https://github.com/fast-pack/streamvbyte/archive/refs/tags/v3.3.1.tar.gz"
  sha256 "a27470a28eb32b1cbb51726732503b17cc913f302bc2ad304d26c17e73bda5b9"
  license "Apache-2.0"
  head "https://github.com/fast-pack/streamvbyte.git", branch: "master"

  bottle do
    manifest_sha256 "22406f1de15d4e8908e330465f212e57c3902dca5b61f7e04ec8219663e61d75"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d82f9bb4a94514a6b6171541ff50f6812c381311c1355cce13149b22286e773"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72575414f7b633e7125c2b8a00ad697c7baf746432b4c8c04ffe7afa895f8ec1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbaa60b88f02b8744627a67aceeeeb5ceef83490a3f640d7228ef9e89fd8aa6d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "30bd4d558e1e5f72f757361590736d0a2a1f65a922d0c85828fa7534352fb2cd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0103483211c1f6a7469a94d8ee2de750de64e8d2b84a2c5ff3dc2ef7f711da40"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Skip downloading CPM which we don't need
    inreplace "CMakeLists.txt", "include(cmake/CPM.cmake)", ""

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_POLICY_VERSION_MINIMUM=3.5", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/example.c"
  end

  test do
    system ENV.cc, pkgshare/"example.c", "-I#{include}", "-L#{lib}", "-lstreamvbyte", "-o", "test"
    system testpath/"test"
  end
end
