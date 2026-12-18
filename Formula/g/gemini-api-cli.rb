class GeminiApiCli < Formula
  desc "CLI for Gemini models, media generation, and managed agents"
  homepage "https://github.com/google-gemini/gemini-api-cli"
  url "https://github.com/google-gemini/gemini-api-cli/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "509039a26d58061ed91adb918d650591c11299733cc594f3a64dda823eebf128"
  license "Apache-2.0"
  head "https://github.com/google-gemini/gemini-api-cli.git", branch: "main"

  bottle do
    manifest_sha256 "c089121b59233dd50b7147aa1680af119061124b2616c198044c99770a363d11"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1b15120527d3646d6776dda9be7b64e8ec127d57711b86c0bfc4ae4ed71db03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1b15120527d3646d6776dda9be7b64e8ec127d57711b86c0bfc4ae4ed71db03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1b15120527d3646d6776dda9be7b64e8ec127d57711b86c0bfc4ae4ed71db03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "05326d57ece269b15b5144ca46821deac0eedc691de76e5e243f155ad085bcc9"
    sha256 cellar: :any,                 x86_64_linux:      "7bf501beb715ef5a0f2f739f9f9d8939c1ec2bafe4f0cb753b5c17195fa42866"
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
