class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.8.tar.gz"
  sha256 "d3847883659b305094f647468f5cb9afd4181eadcef008029710767991f7d69b"
  license "MIT"

  bottle do
    manifest_sha256 "3a687bcf85b65a44862b05b71aa6639580611d3c738a604b3b53673bd5fa896d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b44df42ef6d85acbeb8bd13f33af1020e5dacee24bc0ddffa996e7ab51836161"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a637009b8ec4e166820ffc0786eaf7cbc879513287ea14c944f708c1fb0d1c8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5057b741b6d87333c0acd8654a120283571fdb3563a63c5f133475d6f0c59ab9"
    sha256 cellar: :any,                 arm64_linux:       "9e2d63c9908e9f4bee5a7e4e9666b57b2757bf61e5e40abfb03e1ac333ed5b0d"
    sha256 cellar: :any,                 x86_64_linux:      "30745ba0ec25f8b0e51fbe7ce3a6c077bc63068eab583888b327537e3ba8ecaa"
  end

  depends_on "rust" => :build

  resource "litellm-pricing-json" do
    url "https://raw.githubusercontent.com/BerriAI/litellm/817aca6c9b6dfb7becca8610a9c50b0d16323ff6/model_prices_and_context_window.json"
    version "817aca6c9b6dfb7becca8610a9c50b0d16323ff6"
    sha256 "6f99520376c828784901b5f54678c9f83b49d70ab1c3ec3b96d5dbc65c057b03"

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
