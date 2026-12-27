class Ketch < Formula
  desc "Web search and scraping for agents"
  homepage "https://github.com/1broseidon/ketch"
  url "https://github.com/1broseidon/ketch/archive/refs/tags/v0.22.1.tar.gz"
  sha256 "46153e69a43918aca3cf2da0d047530f9406770fa5943384141ba2a14667519d"
  license "MIT"
  head "https://github.com/1broseidon/ketch.git", branch: "main"

  bottle do
    manifest_sha256 "0ec53922d2359d4ab69e92f0439a640117c92af7adbfd3cd47fcb1d85d1814e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb47c99b5943efc1101a4a0d964b35cbd7e2cec2e2ff9248d24ba249ecc3ba95"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb47c99b5943efc1101a4a0d964b35cbd7e2cec2e2ff9248d24ba249ecc3ba95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb47c99b5943efc1101a4a0d964b35cbd7e2cec2e2ff9248d24ba249ecc3ba95"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e31d1d3c112f973e03264455428849a8cc0eaf6204817d93952442fdcff7139"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1c69b969fce9b601a5f10c7f1c5cc85a525085488206ecb3a72e080f20acc853"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/1broseidon/ketch/cmd.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"ketch", shell_parameter_format: :cobra)
  end

  test do
    ENV["KETCH_NO_UPDATE_NOTIFIER"] = "1"
    html = <<~HTML
      <html>
        <head><title>Ketch extraction test</title></head>
      </html>
    HTML
    result = JSON.parse(pipe_output("#{bin}/ketch extract --json", html, 0))
    assert_equal "Ketch extraction test", result.fetch("title")
    assert_match version.to_s, shell_output("#{bin}/ketch --version")
  end
end
