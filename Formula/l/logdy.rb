class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "7366db515e31545aa0320eca6ed88597a94b6228a5ed56d4cdd6b6d3df0e434a"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "04dd21263e93574857d62c25c234078c323ce44d875cc86cee7fa4e1a8ec1141"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f8086fbfc5c9464e329865a137ddddeffe09ebc5f67b016a6bc6c2c4124017b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f8086fbfc5c9464e329865a137ddddeffe09ebc5f67b016a6bc6c2c4124017b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f8086fbfc5c9464e329865a137ddddeffe09ebc5f67b016a6bc6c2c4124017b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1a71a184896d838b807fd41058a833f1e33f1f4c76c1a037da2258b75a86313a"
    sha256 cellar: :any,                 x86_64_linux:      "27b4e121e4d0111882c9a561828a8be3c4bb1ae9a0d8c109bbec7b7c85210202"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
