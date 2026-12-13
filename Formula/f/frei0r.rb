class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.9.1.tar.gz"
  sha256 "8bc246393b7b59136bc92abf9ead368ee0a964369ef88d99bb95cddfab07ffd1"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "6c5ced8acf3065b98a00f9f0054e76f9ea110c4f6dfdb12a3ad21d078dd9df0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "960cf1d5d1bcd39c7c906d5c0f89fd4cd958faef86461be8f24f64f4b914a2cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0550d1148c2214f8b09729059d53cc1f4938a5ca66210de8245b3eac033b08fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50ef1024efe79a19291be30ce13e23ec1bec3b17b9db6053ba84444320355b96"
    sha256 cellar: :any,                 arm64_linux:       "560e8cb0b218e88f8f012cea6c711ae602c9f4f33a50dc5e19dd5054b00bf7f4"
    sha256 cellar: :any,                 x86_64_linux:      "b1a4c3500ea40e473ef1bc6d281b5fa5f49034e25b59f659153fc126c61aba1a"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Skip the Linux-only `shadert0y` filter, which needs OpenGL/EGL from `mesa`
    inreplace "src/filter/CMakeLists.txt", "add_subdirectory (shadert0y)", ""

    args = %w[
      -DWITHOUT_OPENCV=ON
      -DWITHOUT_GAVL=ON
      -DWITHOUT_CAIRO=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <frei0r.h>

      int main()
      {
        int mver = FREI0R_MAJOR_VERSION;
        if (mver != 0) {
          return 0;
        } else {
          return 1;
        }
      }
    C
    system ENV.cc, "-L#{lib}", "test.c", "-o", "test"
    system "./test"
  end
end
