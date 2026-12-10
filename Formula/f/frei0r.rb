class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.9.0.tar.gz"
  sha256 "55255455fdb9d1c5431f93a1da02ab598bc9805dcdda2b0bc716d02dfe950e9e"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "c3ac98d97e63e0f2344fb3dd9357a54aca2bde76ff864c3dda3d1ace0600f99e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "262c5a13652d7f156dab0a603d640043c325fcd7b3c48f33a2112f43bbe1af5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bb614ba5a28592519fe7be353319ac99619fe3bbc28d4ae7c53a5baf24b0e63"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6f57f9a7f3dd80b95e429960c7a59b11ed9f696717fca9d714ab808a8644698"
    sha256 cellar: :any,                 arm64_linux:       "9c743977374b8597d30504eea2ad9535f1fd90b6b8a527e28d0f50c4388fc1fe"
    sha256 cellar: :any,                 x86_64_linux:      "f015881c1707d00cad166015c963c46f045cb49976301cd6703f9efebc264fca"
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
