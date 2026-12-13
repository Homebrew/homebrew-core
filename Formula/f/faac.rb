class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.0.1.tar.gz"
  sha256 "add89f93bbbbe3b7df3c17124719853b47dc3ae1f07afc35bd57ecc2816044a9"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "b6ed89853a73c33c21dd2a9008bdbbeb8e3ef3a7a2ffa34d6ce6e0b4b29ded79"
    sha256 cellar: :any, arm64_golden_gate: "e026cbc635a4131b28c12a91fdaee4523ba69ad22c01725d58b2d1ece831dfbe"
    sha256 cellar: :any, arm64_tahoe:       "7a409f96b219101f7fab0018b887704f5a79715d2c2667ded638ac01a03cbdd8"
    sha256 cellar: :any, arm64_sequoia:     "10a2c567b30d93dd373d6455a991987c753b95383a1fd593493837af51ea0b56"
    sha256 cellar: :any, arm64_linux:       "a292496664ddcbbbfed4ece3c03d7e210429837757e72c62a8e874697c5579e1"
    sha256 cellar: :any, x86_64_linux:      "a6ffaf7f36d957f695b586cd71eaf69c7f6f956dea1e998368f021c2b66a22e5"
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
