class Faad2 < Formula
  desc "ISO AAC audio decoder compatibility shim"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faad2/archive/refs/tags/2.12.0.tar.gz"
  sha256 "69e4f048c6aec5a099b2b8ca318dcb1c224d1056be0b320e8f7d11706016b1ec"
  license "GPL-2.0-or-later"
  compatibility_version 2

  bottle do
    manifest_sha256 "b227196c4e7cae4fc972160e582eac716a281122e56eefb0324e0fea6a2156fb"
    sha256 cellar: :any, arm64_golden_gate: "be31050b8f148f13675c89b269bec5a3d2cc9c0465f3c47aa61294d29b5165e0"
    sha256 cellar: :any, arm64_tahoe:       "fb7332240f71affd9fc409824586c8f739526cc12027c72f62209468cf280eee"
    sha256 cellar: :any, arm64_sequoia:     "490f64ee4c3f8b59919aed46cd89f29a13e154d7edd354a37d245f4805f2c9e7"
    sha256 cellar: :any, arm64_linux:       "17eab06e41c4f429181eebb7acf30c1a6ae8f55247c04dba513ea75540e628ea"
    sha256 cellar: :any, x86_64_linux:      "1f0f68de3dbe7eefd4af574b28b97895b3468927a3e6b60ada94f45f60fac093"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "faac"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DFAAC_USE_BUNDLED_SOURCE=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_path_exists lib/shared_library("libfaad_drm", 2)

    (testpath/"test.c").write <<~C
      #include <neaacdec.h>

      int main(void)
      {
        NeAACDecHandle h = NeAACDecOpen();
        if (!h) return 1;
        NeAACDecClose(h);
        return 0;
      }
    C
    ENV.prepend_path "PKG_CONFIG_PATH", lib/"pkgconfig"
    flags = shell_output("pkgconf --cflags --libs faad2").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags, "-Wl,-rpath,#{lib}"
    system "./test"
  end
end
