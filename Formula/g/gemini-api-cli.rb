class GeminiApiCli < Formula
  desc "CLI for Gemini models, media generation, and managed agents"
  homepage "https://github.com/google-gemini/gemini-api-cli"
  url "https://github.com/google-gemini/gemini-api-cli/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "cd56ebeabd798f95c39950f20d3a84d20dd4d0116abfd2d84af3649662682b65"
  license "Apache-2.0"
  head "https://github.com/google-gemini/gemini-api-cli.git", branch: "main"

  bottle do
    manifest_sha256 "42b71484a3af7108d7a5dcbe5d41d169f518de2763d1135498f91f876e60f0d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bf5ba5afe8129546dd3baa1a0b209e681d442bd22184d85235e6414f5e72f17"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bf5ba5afe8129546dd3baa1a0b209e681d442bd22184d85235e6414f5e72f17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5bf5ba5afe8129546dd3baa1a0b209e681d442bd22184d85235e6414f5e72f17"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "042372329850c28019f0ba8d88ddb1b5fd5756631b607693e3ce87f2c61e3eba"
    sha256 cellar: :any,                 x86_64_linux:      "af63fcae16570635204321b8cbe76584ec1441762779b14f5b930ce85ba95d59"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(output: bin/"gemini-api", ldflags:), "./cmd/gemini-api"

    generate_completions_from_executable(bin/"gemini-api", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gemini-api version")

    ENV["GEMINI_API_KEY"] = "test-key"
    ENV["GEMINI_NO_KEYRING"] = "1"
    output = shell_output("#{bin}/gemini-api generate 'Hello from Homebrew' --dry-run --output-format json")
    json = JSON.parse(output)
    assert json["dry_run"]
    assert_equal "POST", json.dig("request", "method")
    assert_equal "Hello from Homebrew", json.dig("request", "body", "input")
  end
end
