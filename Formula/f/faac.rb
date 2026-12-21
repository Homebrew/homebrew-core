class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.1.1.tar.gz"
  sha256 "606daf51a3ac15b2a269bc5be2a04cd72e214c2de3864bc5d7dcdc3976083005"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    manifest_sha256 "1c497609056b4d6723aa739799c55f9f898cf5d230fd1af3003ed823f0a27a59"
    sha256 cellar: :any, arm64_golden_gate: "20923359cc36383de375eb5cd5dcac9e07bb9c18ca305200f4e433e630832f82"
    sha256 cellar: :any, arm64_tahoe:       "6211dae7bfbd8b48e378f2cf4194fb78399f595a37f8f656aae6d340f28ba62a"
    sha256 cellar: :any, arm64_sequoia:     "e01a58eacb46ddb07fd293d86f9638f63e057fcf4692d49698d0cbe2047ac831"
    sha256 cellar: :any, arm64_linux:       "5bea8e495fabe1ccc22667ee27e8a90a3b155036c4a535118a7823a04e2e8e61"
    sha256 cellar: :any, x86_64_linux:      "38587dd3d4b61bc26429b1b592e3f37898300dbafbc194c76b95f72773e0fc40"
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
