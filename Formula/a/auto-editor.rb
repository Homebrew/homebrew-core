class AutoEditor < Formula
  desc "Effort free video editing!"
  homepage "https://auto-editor.com"
  url "https://github.com/WyattBlue/auto-editor/archive/refs/tags/31.13.0.tar.gz"
  sha256 "f02644e2253bb073f50d12fa6cd1343ffef9b956774da2fb88eec5c629869627"
  license "Unlicense"
  head "https://github.com/WyattBlue/auto-editor.git", branch: "master"

  bottle do
    manifest_sha256 "66d2d8347609e813337934207ba206fe185665dbde3d710e8ae1820d03517eb2"
    sha256 cellar: :any, arm64_golden_gate: "29abd0c6395fa05deb4de35eb4316a970a06190416768fbed9ebdb6415aab7d7"
    sha256 cellar: :any, arm64_tahoe:       "ebdb33c4e467cfef2f816333c66a2c070bcd97dc55e76cdf05faf47e6d2486b0"
    sha256 cellar: :any, arm64_sequoia:     "ed84b7a57a524576d6c994c81d428fb0ca8ecb4e616a71b591b9ec3f744a6b9c"
    sha256 cellar: :any, arm64_linux:       "2d559edb557852c60e228315632262c32f7ab62c33322c23555bf9b4f3642155"
    sha256 cellar: :any, x86_64_linux:      "34708c6a0fde8176d2d3017669e3576e8747080141ced3b4faffb834212aa1c6"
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
