class GeminiApiCli < Formula
  desc "CLI for Gemini models, media generation, and managed agents"
  homepage "https://github.com/google-gemini/gemini-api-cli"
  url "https://github.com/google-gemini/gemini-api-cli/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "5c0d3eb63df6c6c1c13c10a2dd2f4dba4a0dfa7a2c38dc96722410ce9f157193"
  license "Apache-2.0"
  head "https://github.com/google-gemini/gemini-api-cli.git", branch: "main"

  bottle do
    manifest_sha256 "a535960bd97795d7b69a5f2ba65fb019b355f11e5918f6721d5dc85fd482efc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7933b0ce3e5a99099e591b0d5e9e013c122ba730b4f00a486203e4f5577d2542"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7933b0ce3e5a99099e591b0d5e9e013c122ba730b4f00a486203e4f5577d2542"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7933b0ce3e5a99099e591b0d5e9e013c122ba730b4f00a486203e4f5577d2542"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8c6efa63c1e47691297760ac7e3da2b2abb385561879e48d8a94730894722a0"
    sha256 cellar: :any,                 x86_64_linux:      "bc6727867d84a6a3f680185c2ca9a0e1b7d4bb29d51d6a1c1bf793df068a7922"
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
