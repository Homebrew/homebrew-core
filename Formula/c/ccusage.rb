class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.4.tar.gz"
  sha256 "411449c971e80ab38d4c012c2b5c59cab002b170ce9265e131a58f6486fe85d5"
  license "MIT"

  bottle do
    manifest_sha256 "113353ba787ca5a384f230e21c2ff0387e1e673fa80be7ab7311259ac9b2360f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "872f01e49dfb45f6e52c140a833bf269013af2ba3800bfb9d25667f47b338d4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "826928ced616fb5d765c08e049503f36b291aba8b0015705dd47eba4338069c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5fd7e90cec24bcef39dc90fb7271334764efb1ed8d361a083879a92a54e8f9f4"
    sha256 cellar: :any,                 arm64_linux:       "24a2b5f24839004622bc4dca11719ca5abdd21bf5a93264ff3cd979ae8f005e2"
    sha256 cellar: :any,                 x86_64_linux:      "a7616aa30968ab08867b3a936c10404ab202068ade361d238e80db20352fdc83"
  end

  depends_on "rust" => :build

  resource "litellm-pricing-json" do
    url "https://raw.githubusercontent.com/BerriAI/litellm/4245250aea426c9f27b39a3f75bb611a036eeb1d/model_prices_and_context_window.json"
    version "4245250aea426c9f27b39a3f75bb611a036eeb1d"
    sha256 "5c57274b8b388e6c5e94a22fd1b608b52363c5faebf915a6a7c05f09ce057d56"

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
