class Ccusage < Formula
  desc "CLI tool for analyzing Claude Code usage from local JSONL files"
  homepage "https://github.com/ccusage/ccusage"
  url "https://github.com/ccusage/ccusage/archive/refs/tags/v20.1.4.tar.gz"
  sha256 "411449c971e80ab38d4c012c2b5c59cab002b170ce9265e131a58f6486fe85d5"
  license "MIT"

  bottle do
    manifest_sha256 "eb53ec13f06a0e6b061e1bbf386f3246f3f5c08f7ddc1f9f66de68ea4a4e663a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "224eef115fd364d0daafea7c7423b60285f380acf8ec8cd19d4052e40475f8cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06254eea3f18b9eba37a29a6ede952622a4221a27e68f695c12c928fc28fe035"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3844831d00ba94a8afb2c71d5eae317ab25fa97930d1842882c607348008e90a"
    sha256 cellar: :any,                 arm64_linux:       "7a141fde14b07bdae460ff55ec6d3ffe6303a5d3c8f2002efa57bc060bd35808"
    sha256 cellar: :any,                 x86_64_linux:      "9fc8840145b51e64710085dbdc9873893fb795d6fbe13e087f501725fa6def32"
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
