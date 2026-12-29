class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.6.tar.gz"
  sha256 "2957304e732b7627fa71a1f0c19b7b15a67dac3ffccd52de7f30b87852d9ed52"
  license "MIT"

  bottle do
    manifest_sha256 "93cb648dcc0aae80aa9d5c38d5a09a718524110467d98da7c2e6895cbb70dfa8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9a257c5f145abc5d4ae94ee3275005db78112b411652f5cd1a77ee53fb553dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f1138dccb2780ff64b3ede417a65b232e006da78fa275b00276ec4dc828e428"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f74d5e106c41914413f310999815a2ab3fd009069c87582783b87a98f7cbe984"
    sha256 cellar: :any,                 arm64_linux:       "20abe40730625193c1c417fbd18374d1eb971a308f2ab3441ef75c7a55a8031a"
    sha256 cellar: :any,                 x86_64_linux:      "cb0cf5bb0a5c3c3a11989dd4043fa7c8bbc0eb7b8f342181ea725c0ed1441a4f"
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
