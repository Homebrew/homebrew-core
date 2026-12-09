class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.3.tar.gz"
  sha256 "50efa9e4f2d1cd49bf1124b26f262b79882aa17c7b9e7710b7d3853fac77b41d"
  license "MIT"

  bottle do
    manifest_sha256 "8e9c34ceff50aea55526c151160b2cfd9f8381235508edb98b48d6a634399bd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "166658e7e028744cf6fa7829b8df7cb2c90157b47cff9140628c9dfaa8b478c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf1d84bb473b6493245b32f53d63d5a2456bdc74dd453b419c9e39d619344b49"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf87209b19b21eb2d016d4536b2a904b3e9feab11e1b5964a7501fd629602443"
    sha256 cellar: :any,                 arm64_linux:       "98479a1a8aa32bd453b8b64a2641a3e853216310e63f5e69e3817c66a5b4c82b"
    sha256 cellar: :any,                 x86_64_linux:      "f6bb0122fddcdf2ac0e9742e94c6f31d96dc38557dffdd009cbe31f62f1424f2"
  end

  depends_on "rust" => :build

  resource "litellm-pricing-json" do
    url "https://raw.githubusercontent.com/BerriAI/litellm/5ef2d361f991a1786ed1dcc02923b03b36f9923a/model_prices_and_context_window.json"
    version "5ef2d361f991a1786ed1dcc02923b03b36f9923a"
    sha256 "4d0def7e3cc34da66e35eef94cf38582adbcba1d3a43071e5287c7e232b0df6b"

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
