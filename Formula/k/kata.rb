class Kata < Formula
  desc "Local-first, federated issue tracker for humans and coding agents"
  homepage "https://katatracker.com"
  url "https://github.com/kenn-io/kata/releases/download/v0.25.0/kata_0.25.0_source.tar.gz"
  sha256 "930aef93f501d096709386b4d9d2a5893c41a8f95f053f32c1f1f3c890afc6b0"
  license "MIT"

  bottle do
    manifest_sha256 "3ab38b11e40b1ed1105774023632dad46e93d9a26a7ba090932e003e1a07dad8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8ba8f9ccbd6a0cebbc8b8779e28ee62d4d76cec8ac00f95a691707a65ee15be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8ba8f9ccbd6a0cebbc8b8779e28ee62d4d76cec8ac00f95a691707a65ee15be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8ba8f9ccbd6a0cebbc8b8779e28ee62d4d76cec8ac00f95a691707a65ee15be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "75286db565754e31a22ad581a1abfeaa8d479c92d1aa00f5a5dee9b12902969d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "67042bc13901ffe8b4d4f6ab70a17c047e3b5128f651fa91826b86e3cc14b675"
  end

  depends_on "go" => :build

  # `test do` block needs network access for `kata init`
  allow_network_access! :test

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X go.kenn.io/kata/internal/version.Version=v#{version}
      -X go.kenn.io/kata/internal/version.Distribution=homebrew
      -X go.kenn.io/kata/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "-mod=vendor", "-buildvcs=false", "./cmd/kata"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kata version")

    ENV["KATA_HOME"] = testpath/"kata-home"
    ENV["KATA_TELEMETRY_ENABLED"] = "0"
    begin
      system bin/"kata", "init", "--project", "homebrew-test"
      system bin/"kata", "create", "Homebrew test issue"
      assert_match "Homebrew test issue", shell_output("#{bin}/kata list")
    ensure
      system bin/"kata", "daemon", "stop"
    end
  end
end
