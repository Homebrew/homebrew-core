class WhisperkitCli < Formula
  desc "Swift native on-device speech recognition with Whisper for Apple Silicon"
  homepage "https://github.com/argmaxinc/argmax-oss-swift"
  url "https://github.com/argmaxinc/argmax-oss-swift/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "40e75cfa44f6363e28dad2ff6fdc5e7b0fdb8b245b3ad4188cea79b84da054e1"
  license "MIT"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "8d800008c424726bd0590c262dcde5bb44fe287186a583a9d14ab2d42a4c6490"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31d622fe0f7c13b4af885a85922f69bd409007bfcda3aa01e5fae43114a4d2a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d02ae698761c3298c6889f78dc42a1322b98709417b0083fefe23874cc12229"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bdf917e25c33e35f34c0985e710a8c0b27e5401146c4359a1815d18d26514dc1"
  end

  depends_on xcode: ["16.0", :build]
  depends_on arch: :arm64
  depends_on macos: :ventura

  uses_from_macos "swift"

  # Test downloads a Whisper model from Hugging Face
  allow_network_access! :test

  def fetch
    # BUILD_ALL enables additional dependencies in Package.swift and must
    # match `install`. SwiftPM tries to apply its own sandbox, which cannot
    # nest inside the build sandbox; Homebrew's sandbox still confines the
    # whole process.
    ENV["BUILD_ALL"] = "1"
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    ENV["BUILD_ALL"] = "1"
    system "swift", "build", "--product", "whisperkit-cli", *std_swift_args
    bin.install ".build/release/whisperkit-cli"
    generate_completions_from_executable(bin/"whisperkit-cli", "--generate-completion-script")
  end

  test do
    mkdir_p "#{testpath}/tokenizer"
    mkdir_p "#{testpath}/model"
    test_file = test_fixtures("test.mp3")

    # Will crash in sandbox so using pipe_output to ignore exit codes and only checking initialization
    output = pipe_output("#{bin}/whisperkit-cli transcribe --model tiny --download-model-path #{testpath}/model " \
                         "--download-tokenizer-path #{testpath}/tokenizer --audio-path #{test_file} --verbose")
    assert_match "Model initialization complete", output
  end
end
