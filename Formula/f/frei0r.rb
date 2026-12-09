class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.8.1.tar.gz"
  sha256 "0883cb48f4de9d2f3dc56fc07d9c2f4aa09e976521bbf7b8e2a5e308bc6f40c2"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "89e4ee012738502853fed474a80521a56234cc523b7c29e5cd145426778a3c35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "054ab11c7f3a00662891e80881badd82b1affe42f46d467798274b359791bfe3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1caa0515d800d36eaf02bce1a51c67cfa6902e68c28036d80067559cfbf6335"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e23d12706fb7588235acd5c62f47f2152527484e12e0f25de01ee9d0f54ec31"
    sha256 cellar: :any,                 arm64_linux:       "4131f53a8e83177485a9f09e00d736455d28f05a3d4283f219f9f0a2be5e3d2d"
    sha256 cellar: :any,                 x86_64_linux:      "5178ed8a2bcc6c06a701e2db557e55f0d93d6557888a658a9a64884be04686cf"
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
