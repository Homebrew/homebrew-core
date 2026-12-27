class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "9dbd025c90b828aabc20e0ec51fbbf707f3255d42839d826b2ab5273bde40291"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "94bf3830c02a28850cf578635b4067de8336b7a33ac1a5b4a2f13d85035cc9b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eafdb19793337082e414e42d732467d23b534155559c7e44c0d9ba80c029228e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9c25bb2bfbcbd2e64018f024ee7292826280449f2dc92a40ccd52981694d3863"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea66c861c2096f3486d3de52934c74e875f6d9974d4eec876d4d6da34a0d1ee7"
    sha256 cellar: :any,                 arm64_linux:       "5ec56c09dcc5a1e9a4a2edf8e83499ecfcbb1becb90f013163b8ff1de75e596b"
    sha256 cellar: :any,                 x86_64_linux:      "340972cc11c4c500bc42246f1e16ace518878d7d6b50c0dc475dce760da097a8"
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
