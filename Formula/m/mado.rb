class Mado < Formula
  desc "Fast Markdown linter written in Rust"
  homepage "https://github.com/akiomik/mado"
  url "https://github.com/akiomik/mado/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "2a3e93fd6989ef0550e05c3c4540ffdeca9070614963b98a4a86dbc326d093f4"
  license "Apache-2.0"
  head "https://github.com/akiomik/mado.git", branch: "main"

  bottle do
    manifest_sha256 "df565717b70d834c5b5c0780cd61b405a6571947fbd77d83f767aa5c102700eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "191d79e611fb1ee763e0d0817e3c7e2a55094fde1a82e9fb1d6dae110686a768"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b36e04ee037a4fc5f0e9d1dc914248e23d030441ef0434bcd8b8c7edcf186c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11296c1c1868b4d526cd7fd8faf2f582229c90b3d217db2f61fd8f3cf8ae4419"
    sha256 cellar: :any,                 arm64_linux:       "1a4dce4f4ed6ad0d48baca091816178a39a62e1400d1c2a94a5359cb7c1bda37"
    sha256 cellar: :any,                 x86_64_linux:      "3b8706e2a25f600d67dd4dfe4e543609f6640f5f4eae13397d1112255dc0942d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mado --version")

    (testpath/"bad.md").write <<~MARKDOWN
      # Heading 1
      body without blank line
    MARKDOWN
    refute_empty shell_output("#{bin}/mado check #{testpath}/bad.md 2>&1", 1)

    (testpath/"good.md").write <<~MARKDOWN
      # Heading 1

      body with blank line
    MARKDOWN
    assert_match "All checks passed!", shell_output("#{bin}/mado check #{testpath}/good.md")
  end
end
