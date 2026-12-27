class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.1.2.tar.gz"
  sha256 "104049c62240d09cf1c98ebf842488dc2cecfccd510aaba36f7ef4cc0d39e6d9"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "41a7475129340942dd4062221cd874e3bfd4f67d31f9d31880e553ea4c79b335"
    sha256 cellar: :any, arm64_golden_gate: "a0451b48857190b8d57e3cd56881a81970e539480a3ce02a0c7a26d44fe01bbd"
    sha256 cellar: :any, arm64_tahoe:       "b651d80e91b3ea4917a908c74df330024e64c54daf8cc03a73074e41a73fa38f"
    sha256 cellar: :any, arm64_sequoia:     "b4618dfeba5f09fda5a5a91e5d7d4bbb2ef8bd51e9cfab16eb1866c82969aa10"
    sha256 cellar: :any, arm64_linux:       "2f09b5a2a9aa06f13b6280953978d6410f7632231cf367b4935d61c8e4947bdb"
    sha256 cellar: :any, x86_64_linux:      "afe375917511ee4cac8a087a0b03b54c5f158356ea81fa481100b7eb514101ff"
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
