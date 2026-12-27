class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "9dbd025c90b828aabc20e0ec51fbbf707f3255d42839d826b2ab5273bde40291"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "2ff82ff5b4bc664e9f34a629d1bace5ccdef2a198c225c3e9d6e8b1198d90fea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a9120c5abd5ecb168fc412e917462a7c606f6854d47c4080c814ef3a3322e86"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a7723c3d99caba8265e14bf8e7eb3d7234de44fe406013e59a57805531f9c54"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b102b32d33f4284d522e4a71058bd8ec9cdc0f298a0a3d615789baf04341dc5e"
    sha256 cellar: :any,                 arm64_linux:       "8df6f4077667ad4f257ea1a0d7414a18b2a5685ebab28a076fdec9c3b25710c1"
    sha256 cellar: :any,                 x86_64_linux:      "7b219e42a0f57d908685c181bbfbac93b3a7bcbdedb4db5dfc1f75d2fc5def15"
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
