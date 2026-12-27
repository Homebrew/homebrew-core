class Libyojimbo < Formula
  desc "Secure client/server network protocol library for multiplayer games"
  homepage "https://github.com/mas-bandwidth/yojimbo"
  url "https://github.com/mas-bandwidth/yojimbo/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "d35f8d828584e9345183e0ff566d4131a956937ec4afeffe79a0049bc6a637c1"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "12c1f53ece7879fc222bf2382793349ea3a251bfce1651f4ea2a847fafa09f09"
    sha256 cellar: :any, arm64_golden_gate: "6be60dddffcbff6852d81971a3b0d750ef48b5e6fd5daec65995118f96df960b"
    sha256 cellar: :any, arm64_tahoe:       "75ba4e592475d690a28aa265a1df32785e7c1915c161d23276373c36100857cc"
    sha256 cellar: :any, arm64_sequoia:     "68349526209dbf466d9090f3777da7bd4e929ab4d80835b3cabc4288f0adbf47"
    sha256 cellar: :any, arm64_linux:       "9978115983ba9a55e29de17aa46d8a417b920dec8766b1858f9f359cba237109"
    sha256 cellar: :any, x86_64_linux:      "faf1d603568365ce31212016403ed0f11fc2028483ed3c49868288014864a86d"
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
