class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.5.tar.gz"
  sha256 "14facf5f36aa92e1b67cd31ab4d3e5f75a89dd07bad9be4e2002826f2a0f44f3"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4e6e06e31bb6ca779bebf88cb557cc91c0096aacb1469dae23c8ef365d2b0f13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91a7641f4e1d005b68e944d3dd7a1c1516e2bfca503dfe27dd07c2100f139d81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df370b8d00e883485160bb49b3506fd2d28b4c56d3be03593a0045ce408ef597"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54e72b705562666420cc96dd619302b46827c51c7ded45c544d2d57e25628d8f"
    sha256 cellar: :any,                 arm64_linux:       "fbe27aaf075cf215f05be652c79c5c404a132533312327ddc7a818c50dbcf4c4"
    sha256 cellar: :any,                 x86_64_linux:      "616a5ee855bdaae4566559a4638eea88cc949b347b266d585e6124239db45c98"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rumdl", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rumdl version")

    (testpath/"test-bad.md").write <<~MARKDOWN
      # Header 1
      body
    MARKDOWN
    (testpath/"test-good.md").write <<~MARKDOWN
      # Header 1

      body
    MARKDOWN

    assert_match "Success", shell_output("#{bin}/rumdl check test-good.md")
    assert_match "MD022", shell_output("#{bin}/rumdl check test-bad.md 2>&1", 1)
    assert_match "Fixed", shell_output("#{bin}/rumdl fmt test-bad.md")
    assert_equal (testpath/"test-good.md").read, (testpath/"test-bad.md").read
  end
end
