class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.7.tar.gz"
  sha256 "c428ac1803cd0c58a381b6234dfd6de30c6af48cd52e3b62168d92741ba0454c"
  license "MIT"

  bottle do
    manifest_sha256 "4b46637f684df958101be8cbad8bd887e16db2c9b76976b008f2aa649cefda5a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72565af60faef6ea412919bf66a84bf5646794dec03c40a0527f521e0df3d03f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd762954918124ce865430f719de46e82077b0ad00040936dab0b809d526abb4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54040bf59c4bd268d1ddfd81831bbfa297239e73aa814d98a2c1e278ef5809bd"
    sha256 cellar: :any,                 arm64_linux:       "4349f7ba1b54d95c6f1dd303f4a6f7d4e0254082d7e3fffa0ad4fca8521b572d"
    sha256 cellar: :any,                 x86_64_linux:      "8998525d8165c5f5dd3a06da14ee8bb080f2a8f2d4292f7d609f1fed1cacdc23"
  end

  depends_on "rust" => :build

  resource "litellm-pricing-json" do
    url "https://raw.githubusercontent.com/BerriAI/litellm/3730a82f6dfe5e9c972058eee30517cec209c9ff/model_prices_and_context_window.json"
    version "3730a82f6dfe5e9c972058eee30517cec209c9ff"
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
