class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.2.tar.gz"
  sha256 "19688741d3846f87c0e8a2ad6de78536d392db83bfca6f4b6c1bbe01d3655f3c"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "ea1aa0ae32bdab087ff1d388c56ecb2e03de140d738d6a664e27af4992ce99ed"
    sha256 cellar: :any, arm64_golden_gate: "e29e6707616dbf38b2a11b9bad1df9fea6fcf5755ef5928ffb2b9ab2b9421568"
    sha256 cellar: :any, arm64_tahoe:       "35851932ed3d5bec4f1363c396f8927554b31b77641cefdc14e27c51dca72247"
    sha256 cellar: :any, arm64_sequoia:     "d021a759eec73f539c102d73be0174acc5d959af2150a86363a6878610c1cf7f"
    sha256 cellar: :any, arm64_linux:       "4f9ead6871aed70a705e6aebc953d3a358dc36ae4153b8ea815c9667a6e98341"
    sha256 cellar: :any, x86_64_linux:      "6881bd2b0832043f9d4b833cef62302018d33d027f27f58a396a59a609c46aed"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  link_overwrite "bin/faad", "share/man/man1/faad.1"

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    cp test_fixtures("test.wav"), testpath/"in.wav"
    system bin/"faac", "-b", "32", "in.wav", "-o", "out.m4a"
    assert_path_exists testpath/"out.m4a"

    system bin/"faad", "-o", "back.wav", "out.m4a"
    assert_path_exists testpath/"back.wav"

    system bin/"faam", "info", "out.m4a"

    system bin/"faar", "-r", "48000", "in.wav", "re.wav"
    assert_path_exists testpath/"re.wav"
  end
end
