class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.4.tar.gz"
  sha256 "fa8bf25f5ed721dbe26ddcc040a24746bf6b14aa271dc1876b45a3c022c70eba"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7d81daac49a47b0a718d7112f5b81f82f133804323a07b60dedcebff61776ea4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b796ba32dd0136bc510c22d2721badbd2ca058ceea4bf34bde19b9954bedf9c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d18985e4058bc83b4aee4f57e4f29dc79c4c4ccd6812855182767f4ceda0db8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52c2014207b3f7bd79b5a5e029c36effee78268a77937077a1ffc81ecf415aa2"
    sha256 cellar: :any,                 arm64_linux:       "023963a995f8e8f7fb17c7e89b8655fc2de9174801d103bf275f9e55a0da4211"
    sha256 cellar: :any,                 x86_64_linux:      "fd6321dcd0dea0e9c40a360f086d127ce94c0415e4723267d295fdcaa183d6fd"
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
