class Sheenbidi < Formula
  desc "Fast and stable implementation of the Unicode Bidirectional Algorithm"
  homepage "https://github.com/Tehreer/SheenBidi"
  url "https://github.com/Tehreer/SheenBidi/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "623545ee563622f60e87a8bdb9c4ae708d979416dcaad10d497ac06c5cd5dac1"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2e7c9c419e078ccff6d71ef589a5ddf01d3ee5a77928a927c9fb8ef53135efe7"
    sha256 cellar: :any, arm64_golden_gate: "cc85084f1ea8b7b41179f48307bb337624e910986c8fc478ac22ca1e0999e673"
    sha256 cellar: :any, arm64_tahoe:       "8a216a3b00644aad4870293bda5235339d2033a96589d67dd04ce035f2fec0bd"
    sha256 cellar: :any, arm64_sequoia:     "fbf0bacfe536d52d9f7c3dc1540f4b1fa88540d054970fc4ba6911040efe247a"
    sha256 cellar: :any, arm64_linux:       "23174a32b56786c79b311854b00c05886645bf548196086405c66fb3c9ffdb9d"
    sha256 cellar: :any, x86_64_linux:      "6f480090da793abaab5e8db172c11126ccaacc193a3e39b1a8e2b03048bc0777"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    args = [
      "-DBUILD_SHARED_LIBS=ON",
      "-DSB_CONFIG_UNITY=ON",
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <SheenBidi/SheenBidi.h>

      int main() {
        const char *version = SBVersionGetString();
        return 0;
      }
    C

    system ENV.cc, "test.c",
                   "-I#{include}",
                   "-L#{lib}", "-lSheenBidi",
                   "-o", "test"
    system "./test"
  end
end
