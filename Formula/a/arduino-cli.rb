class ArduinoCli < Formula
  desc "Arduino command-line interface"
  homepage "https://arduino.github.io/arduino-cli/latest/"
  url "https://github.com/arduino/arduino-cli/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "4f4ed5e6a8f9fbdb4e87f9c437bb73a728e8382fff6d077106ca30c6363079e5"
  license "GPL-3.0-only"
  head "https://github.com/arduino/arduino-cli.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7f0d69542bd429e655ab697f4bdaba0a9ab8101bbf9eb8a444e88e9f6e96b6f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5ff18db645048250d1a304edb6e2522969be6e7cba49570964294a17754b5724"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0393afdaf4386023aa32a9b0b9cc0bcb42fd122bf96a25d1433ac21fb5b20d65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9a6a3464ce2594502e8dcc77e6dc937eb1677e089486cca272f6039897b3613"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b68f972c2b113c284b1253e28993ebd04ea10e371695dc631f6b344d16efe48"
    sha256 cellar: :any,                 x86_64_linux:      "1b35173701be93fc6891f18cdd6483667efddc1bea256f37c3f856889fb5988e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/arduino/arduino-cli/internal/version.versionString=#{version}
      -X github.com/arduino/arduino-cli/internal/version.commit=#{tap.user}
      -X github.com/arduino/arduino-cli/internal/version.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"arduino-cli", shell_parameter_format: :cobra)
  end

  test do
    system bin/"arduino-cli", "sketch", "new", "test_sketch"
    assert_path_exists testpath/"test_sketch/test_sketch.ino"

    assert_match version.to_s, shell_output("#{bin}/arduino-cli version")
  end
end
