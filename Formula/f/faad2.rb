class Faad2 < Formula
  desc "ISO AAC audio decoder compatibility shim"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faad2/archive/refs/tags/2.12.1.tar.gz"
  sha256 "f592b3c11d0d7dc11bf43db9acd93884e115a2e6b98c2d39a335f984776cfa7b"
  license "GPL-2.0-or-later"
  compatibility_version 2

  bottle do
    manifest_sha256 "328a645557db77160600b377b15da28696553a46f7135737db4ac1ccacff6f01"
    sha256 cellar: :any, arm64_golden_gate: "348a67ca384fd3df81794edfe24ee1fa57b24eeb2fb141c3cd3b676382f289f0"
    sha256 cellar: :any, arm64_tahoe:       "11236c5682d6ac45f10c13878b2aadac3ed6c2fb7c24ec856903cca1905f6a87"
    sha256 cellar: :any, arm64_sequoia:     "fa236dadd3db9f9e4a7924c037bf6a4c8978df306b9d26b912418b9d5b561637"
    sha256 cellar: :any, arm64_linux:       "20c8efc6843dbf51672325a2f54c3b9c849906cb67d396c521c43e3ada5eab0a"
    sha256 cellar: :any, x86_64_linux:      "f96b082126ddc434a113f6d804c9a93e869d520b7b68427ae5e8c7c4b2e0d737"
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
