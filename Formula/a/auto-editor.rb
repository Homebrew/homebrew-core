class AutoEditor < Formula
  desc "Effort free video editing!"
  homepage "https://auto-editor.com"
  url "https://github.com/WyattBlue/auto-editor/archive/refs/tags/31.12.0.tar.gz"
  sha256 "c315be2fde0aa2804c844395565ad76368dff2ff0a5481ba1fedb0a10fa8b605"
  license "Unlicense"
  head "https://github.com/WyattBlue/auto-editor.git", branch: "master"

  bottle do
    manifest_sha256 "39f9517357b0bdb5b80c4a6ad921d5085c2dea867bc03ddfa3aa8c7217b17543"
    sha256 cellar: :any, arm64_golden_gate: "2a154b328dce8a03fba162df622d91e0005c0115d7cc69899bd628c2b778bb8b"
    sha256 cellar: :any, arm64_tahoe:       "431086cd17c074f1973b25c79babbf0ddd75e4c37733b3402d4e0e43a7309bb2"
    sha256 cellar: :any, arm64_sequoia:     "a1aace544548f5e731af0bdad373b14298d215c6003f0da1d88a2fcefdd8772e"
    sha256 cellar: :any, arm64_linux:       "90d2a5f53a26bd52d82fd1c06c1bfee67e33f46498180c4f410d4ffcb5a8f2ed"
    sha256 cellar: :any, x86_64_linux:      "4fe07bda2936c7bd62e709f7c892f2132fdc71c9630beb1aa74b0e1f1f69debd"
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
