class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.6.tar.gz"
  sha256 "2957304e732b7627fa71a1f0c19b7b15a67dac3ffccd52de7f30b87852d9ed52"
  license "MIT"

  bottle do
    manifest_sha256 "3204b72c714f6cfc01f8aec393e3d48d8bcc16d3561718b15f2c26e224cc2c49"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10995703475e8a3c9c004ab1434fcbd8459b99db4330def786233aacc453614e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8a29e5a396701587fe9c95bf04a6f8454c3afb9879946fc1caf01d7665b53de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2750f820e4980f15b8bc3fe66eefdcf4d1761383b2010a1133b04e3ab8651558"
    sha256 cellar: :any,                 arm64_linux:       "45c16402df5d200f4b0dfa368e9c7526a8803e7dce6ba58432f70fc4e9ce4cb8"
    sha256 cellar: :any,                 x86_64_linux:      "2a480630ad74c8b4cee507f1f6816e92753af63d1df6ca16a877432fd642a8d4"
  end

  depends_on "rust" => :build

  resource "litellm-pricing-json" do
    url "https://raw.githubusercontent.com/BerriAI/litellm/ae20caf4a2a1b362549b5457b8b57a7a377c8ff2/model_prices_and_context_window.json"
    version "ae20caf4a2a1b362549b5457b8b57a7a377c8ff2"
    sha256 "9ad832f77e94c63de6b776f927f04277b23ea3cb7873d8d0f954b9defd2432af"

    # Fetch the latest available resource
    livecheck do
      url "https://api.github.com/repos/BerriAI/litellm/branches/main"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  deny_network_access!

  def fetch
    ENV["RUSTC_BOOTSTRAP"] = "1"
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    resource("litellm-pricing-json").stage buildpath
    ENV["CCUSAGE_PRICING_JSON_PATH"] = buildpath/"model_prices_and_context_window.json"
    ENV["RUSTC_BOOTSTRAP"] = "1"
    system "cargo", "install", *std_cargo_args(path: "rust/crates/ccusage")
  end

  test do
    ENV["CLAUDE_CONFIG_DIR"] = testpath
    project = testpath/"projects/homebrew"
    project.mkpath
    [["first", 100, 25], ["second", 200, 50]].each do |session, input_tokens, output_tokens|
      (project/"#{session}.jsonl").write JSON.generate(
        timestamp: "2026-05-22T02:34:40.000Z",
        message:   {
          id:    session,
          model: "claude-sonnet-4-20250514",
          usage: { input_tokens:, output_tokens: },
        },
      )
    end

    output = shell_output("#{bin}/ccusage claude daily --offline --json --no-cost --timezone UTC " \
                          "--since 2026-05-22 --until 2026-05-22")
    totals = JSON.parse(output).fetch("totals")
    assert_equal 300, totals.fetch("inputTokens")
    assert_equal 75, totals.fetch("outputTokens")
    assert_equal 375, totals.fetch("totalTokens")
  end
end
