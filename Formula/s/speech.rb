class Speech < Formula
  desc "On-device speech toolkit for Apple Silicon: ASR, TTS, VAD, diarization"
  homepage "https://soniqo.audio"
  url "https://github.com/soniqo/speech-swift/archive/refs/tags/v0.0.31.tar.gz"
  sha256 "f977020053847e998ce18faead2f019625f0456153794519ab23df534ea90861"
  license "Apache-2.0"
  head "https://github.com/soniqo/speech-swift.git", branch: "main"

  bottle do
    manifest_sha256 "32e32ef4f93487580fb367dc0d70f5b9f29735b41c527be07e172424002e6db2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe9fe262bcaacc6327ff9ecf30ae9ee202ac2da81e8105dbb2e93e33f9af942f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a789d56c81a8a8b3c26184d415f83b1e4e8ffe2016ee70509517b1a10db81ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f17ef69614a9ee1049d935ac266fa6bf2eb7c8abce2c181d3a0ff4343486ae4e"
  end

  depends_on xcode: ["16.3", :build]
  depends_on arch: :arm64
  depends_on macos: :sequoia

  allow_network_access! :test

  def fetch
    # Workaround to build with newer metal until mlx-swift 0.32.x with
    # https://github.com/ml-explore/mlx-swift/commit/ab924c82ead3b970caaa1c0ac11171de23f0305a
    if OS.mac? && MacOS.version >= :golden_gate
      inreplace "Package.swift",
                '"https://github.com/ml-explore/mlx-swift", from: "0.30.0")',
                '"https://github.com/ml-explore/mlx-swift", revision: "ab924c82ead3b970caaa1c0ac11171de23f0305a")'
    end
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", *std_swift_args
    system "./scripts/build_mlx_metallib.sh", "release"

    %w[speech speech-server].each do |name|
      libexec.install ".build/release/#{name}"
      bin.write_exec_script libexec/name
    end
    libexec.install ".build/release/mlx.metallib"
    libexec.install Dir[".build/release/*.bundle"]
  end

  test do
    assert_match "--model", shell_output("#{bin}/speech voice-chat --help")

    # Error path: nonexistent input triggers the audio-loading code path and
    # the binary exits non-zero with a CoreAudio error message.
    output = shell_output("#{bin}/speech transcribe /nonexistent.wav 2>&1", 1)
    assert_match "Error", output

    # Server-startup: `speech-server` binds on a port without preloading any
    # model and serves /health.
    port = free_port
    with_test_process(bin/"speech-server", "--host", "127.0.0.1", "--port", port.to_s) do
      sleep 15
      health = shell_output("curl -sf --max-time 5 http://127.0.0.1:#{port}/health")
      assert_match "ok", health
    end
  end
end
