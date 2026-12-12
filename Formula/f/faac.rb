class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.0.1.tar.gz"
  sha256 "add89f93bbbbe3b7df3c17124719853b47dc3ae1f07afc35bd57ecc2816044a9"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "71664487aba2392bb19652c901cb955c0267185466eb6c58d7db670866af8305"
    sha256 cellar: :any, arm64_golden_gate: "9575d018236eaf582eeefbb14c19f741c4c6e9ed25d0628ef2a78666899e487f"
    sha256 cellar: :any, arm64_tahoe:       "67ae941d480afd41a34190abf098de5a989b00156bc59cec931104f6fa00b493"
    sha256 cellar: :any, arm64_sequoia:     "ee9323518188a78dc7bf04b61d68b8170bcbc49e9ea626d81c904a2134e95884"
    sha256 cellar: :any, arm64_linux:       "a78dec7e509670e14711b40d3bdc3c172f638f2ca6580ba9f50114d66bec53a5"
    sha256 cellar: :any, x86_64_linux:      "027885edefd6158a76e03d3ea1ca3f3357ca66c1c72f31b6e04923b0b594e69b"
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
