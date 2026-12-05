class GeminiApiCli < Formula
  desc "CLI for Gemini models, media generation, and managed agents"
  homepage "https://github.com/google-gemini/gemini-api-cli"
  url "https://github.com/google-gemini/gemini-api-cli/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "41252c61d288013c9ebcab26602c4dde1433a62d9691b94819aeaf2f6e882b7a"
  license "Apache-2.0"
  head "https://github.com/google-gemini/gemini-api-cli.git", branch: "main"

  bottle do
    manifest_sha256 "ce4ee0fe945cfe4a33a98fb9573acde5a3d855122999f2d5117af20a4ac4df9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "581350a124a1aac31af6c6ddc956b48fec2fc4963b949c9d4f42dc2e41e394c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "581350a124a1aac31af6c6ddc956b48fec2fc4963b949c9d4f42dc2e41e394c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "581350a124a1aac31af6c6ddc956b48fec2fc4963b949c9d4f42dc2e41e394c3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5baa72d1b1d0344ea06edc3ebcaf762b79668ee8ac650ecf39ab90c959d0112d"
    sha256 cellar: :any,                 x86_64_linux:      "facc47ad3f4c0075a433b96be901fce366f2275dafdd539886fc90a93d47d4ad"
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
