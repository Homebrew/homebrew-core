class Charls < Formula
  desc "C++ JPEG-LS library implementation"
  homepage "https://github.com/team-charls/charls"
  url "https://github.com/team-charls/charls/archive/refs/tags/2.4.6.tar.gz"
  sha256 "f82844f82d533e555791c703033a27386224b6a515fda720deb7b3dc3d7738ad"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/team-charls/charls.git", branch: "main"

  bottle do
    manifest_sha256 "fcc51897c61c378c3eb8a24daaf5abdf8363db41239f8dee7989107b64c3f01a"
    sha256 cellar: :any, arm64_golden_gate: "81f25684f51697dc9dbc03cd77c0709793de34920b3ab4bd95fa0987db5f8df0"
    sha256 cellar: :any, arm64_tahoe:       "2fb5677ac6e895742b4df68daaf8f79c7778997b7a43dbf98f842ebf956f3bd4"
    sha256 cellar: :any, arm64_sequoia:     "725d76989784b1a29c2147e3ca66c7118e32aa20d4684f4c74f1946968cd3731"
    sha256 cellar: :any, arm64_linux:       "40f7c542ef69a98ad372598f37a752c79c33f684785cfcdbb33ca1e07fb4173f"
    sha256 cellar: :any, x86_64_linux:      "9c7b9a647bc5ee73dcaa1e0a453eb9bcb1d31ba53c3f68631fb88961b2e25be5"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DCHARLS_BUILD_TESTS=OFF
      -DCHARLS_BUILD_FUZZ_TEST=OFF
      -DCHARLS_BUILD_SAMPLES=OFF
      -DBUILD_SHARED_LIBS=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <charls/charls.h>
      #include <iostream>

      int main() {
        charls::jpegls_encoder encoder;
        std::cout << "ok" << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++14", "-I#{include}", "-L#{lib}", "-lcharls", "-o", "test"
    assert_equal "ok", shell_output(testpath/"test").chomp
  end
end
