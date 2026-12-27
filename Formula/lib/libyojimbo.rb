class Libyojimbo < Formula
  desc "Secure client/server network protocol library for multiplayer games"
  homepage "https://github.com/mas-bandwidth/yojimbo"
  url "https://github.com/mas-bandwidth/yojimbo/archive/refs/tags/v1.17.1.tar.gz"
  sha256 "afe277c2fb0dde4d4e9e5ed745e394cd5f68038a19aa63346cf4b8c21e417b0e"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "10f9bd9abe7035eb1dd330266af24f66ced3d4ba0876a830c9c24e1dc034e2e7"
    sha256 cellar: :any, arm64_golden_gate: "f573df85b8bd270f9af9f15af75fbeef936d044a15a1f74b553d0eb9920aedca"
    sha256 cellar: :any, arm64_tahoe:       "56e4c74794928528763c3f1e4723cdd7492a3978e973d8e50fb3c48bb0460312"
    sha256 cellar: :any, arm64_sequoia:     "83f2a5adabbcf44062a89ddec481e0e578d0de9faf6a98da4f920d56065f67f1"
    sha256 cellar: :any, arm64_linux:       "ddbd29be8602bc6731e107c169fa6901afc9e32569bd638dc09485a591bd181f"
    sha256 cellar: :any, x86_64_linux:      "f43d48bed2089e5569e91a4086d3ab057c1b68b5e90c7d4618d15023050487d8"
  end

  depends_on "cmake" => :build

  depends_on "libsodium"
  depends_on "netcode"
  depends_on "reliable"
  depends_on "serialize"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DYOJIMBO_SYSTEM_DEPS=ON",
                    "-DYOJIMBO_BUILD_TESTS=OFF",
                    "-DBUILD_SHARED_LIBS=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <yojimbo.h>

      int main() {
        if (!InitializeYojimbo()) {
          return 1;
        }
        ShutdownYojimbo();
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++11", "-I#{include}", "-L#{lib}", "-lyojimbo", "-o", "test"
    system "./test"
  end
end
