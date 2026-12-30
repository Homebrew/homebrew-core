class AutoEditor < Formula
  desc "Effort free video editing!"
  homepage "https://auto-editor.com"
  url "https://github.com/WyattBlue/auto-editor/archive/refs/tags/31.14.0.tar.gz"
  sha256 "94c1976193df1df68ce07d20b7f2aa9e222fea617c1e00c749e5f068b02d271a"
  license "Unlicense"
  head "https://github.com/WyattBlue/auto-editor.git", branch: "master"

  bottle do
    manifest_sha256 "bcbbf681d695231a16fbf1bd379aeb9204f8501704787ae0b64af9194273c9d6"
    sha256 cellar: :any, arm64_golden_gate: "618ee5ea54f66d0e45e103351de2f9c1cf98b9ab8b86bc049572d8d3cb0113fc"
    sha256 cellar: :any, arm64_tahoe:       "e0e69b1532916cb4dc25d21d18583e01dadcbb2857145da5a6d07f848200362f"
    sha256 cellar: :any, arm64_sequoia:     "73db7b4f99f8e44fa4bca1fd6d36500bfcab0f2ef687350b4f19a0fb2f32e7af"
    sha256 cellar: :any, arm64_linux:       "20e0ec3b0bea84a301d4a01d310d91d7bc1331c18d4ebed1249868587ab24ae0"
    sha256 cellar: :any, x86_64_linux:      "4708d6a5076ecd3983f1a65a00dd890c3a0b8a888e635401df780ecbc69e0a04"
  end

  depends_on "nim" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "ggml"
  depends_on "libass"
  depends_on "whisper.cpp"

  resource "homebrew-roboto", :test do
    url "https://fonts.gstatic.com/s/roboto/v18/KFOmCnqEu92Fr1Mu4mxP.ttf"
    sha256 "466989fd178ca6ed13641893b7003e5d6ec36e42c2a816dee71f87b775ea097f"
  end

  deny_network_access!

  def fetch
    system "nimble", "install", "--depsOnly"
  end

  def install
    system "nimble", "brewmake"
    bin.install "auto-editor"
    generate_completions_from_executable(bin/"auto-editor", "completion", "-s", shells: [:zsh])
  end

  test do
    mp4in = testpath/"video.mp4"
    mp4out = testpath/"video_ALTERED.mp4"
    system "ffmpeg", "-filter_complex", "testsrc=rate=1:duration=5", mp4in
    system bin/"auto-editor", mp4in, "--edit", "none"
    assert_match(/Duration: 00:00:05\.00,.*Video: h264/m, shell_output("ffprobe -hide_banner #{mp4out} 2>&1"))

    resource("homebrew-roboto").stage testpath
    system bin/"auto-editor", mp4in, "--edit", "none", "-w:1",
      "text:Hello:font=#{testpath}/KFOmCnqEu92Fr1Mu4mxP.ttf", "-o", testpath/"text.mp4"
    assert_path_exists testpath/"text.mp4"

    whisper = Formula["whisper.cpp"]
    system bin/"auto-editor", "whisper", whisper.pkgshare/"jfk.wav",
      whisper.pkgshare/"for-tests-ggml-tiny.bin"
  end
end
