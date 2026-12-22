class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.1.1.tar.gz"
  sha256 "606daf51a3ac15b2a269bc5be2a04cd72e214c2de3864bc5d7dcdc3976083005"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "ab5d40931e4f5b49173ed854f4c2b2fa8b2b143e398a03dd403ba26eacdc1a3c"
    sha256 cellar: :any, arm64_golden_gate: "f04397e7edb755a7b7c6a5624e4239fbc14775df8ff44ff417bf5a6805b69ab2"
    sha256 cellar: :any, arm64_tahoe:       "dd410fc9bd74040cd860bfda8addd057b66e0fbc27a0a801c4fb791f4f7a77fb"
    sha256 cellar: :any, arm64_sequoia:     "d53f4c9cc8dd2632858f64b9ecc77abeb38ac3f80f63694f9ff328dc2e8c3ab5"
    sha256 cellar: :any, arm64_linux:       "1f0a80fba6baf3991c2041748e78016d1b9ed9ecae6cc5189d351bd93b653eac"
    sha256 cellar: :any, x86_64_linux:      "27cd1bf852375e711bd8b33e807b0ebdf024aec1849234b658812e026d1a463c"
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
