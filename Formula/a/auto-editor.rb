class AutoEditor < Formula
  desc "Effort free video editing!"
  homepage "https://auto-editor.com"
  url "https://github.com/WyattBlue/auto-editor/archive/refs/tags/31.11.0.tar.gz"
  sha256 "c0bbde23faa904fe368aac106cde9018e2aba402f0802040bad404d08c7f4112"
  license "Unlicense"
  head "https://github.com/WyattBlue/auto-editor.git", branch: "master"

  bottle do
    manifest_sha256 "4a795228bb9dc015b233e47fab8de7fa3921a0a6ff32fd5744ac7b03dd9c33a2"
    sha256 cellar: :any, arm64_golden_gate: "c13bd5ef40194aced0dc31965fcb6f8fec14583ee3f3e4435ab0de5dcfd291cb"
    sha256 cellar: :any, arm64_tahoe:       "6e43224675323638b3d14a310210e375b35ff5c1c28ff0003f5817319b79a847"
    sha256 cellar: :any, arm64_sequoia:     "e0a8039823e08026f2cbf98a01f80bffae2a7ea0d26aca590c34d9e9a0c1b196"
    sha256 cellar: :any, arm64_linux:       "b5a21fab1a300f0e2299d728e6d2e34533ab0fe1de518e58783cd23c82e11aa6"
    sha256 cellar: :any, x86_64_linux:      "129b1bc383c876b3f044e5deff7e426da2dd67a6e6586b5dfe53c2362d3866ff"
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
