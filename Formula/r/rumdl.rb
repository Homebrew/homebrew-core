class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "f63a7466e20af1d7ed1eb58122ea550f46ec63c8aff7557b6cd1ab40445d9c3d"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8b72f26d29d09ffb27ce790d53c1a42115faf1065fef7156548bff2d428f40eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51e4ce55763727b80a5b8351acb9aafb80e91d36dc50993b0004e59d14d0dff9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "589a3921c5e0c6f02e96c8b418eb4620578f58a452272ad21ff68f3aac24199d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f6e5b1b1cca13ad579e7b2ef52458d16bd9eb54897ce82ced3bdef69dfeece9"
    sha256 cellar: :any,                 arm64_linux:       "e1584d09c4f233ebfd17d286f485d96664497ba6ff48184ffc05871b386f0108"
    sha256 cellar: :any,                 x86_64_linux:      "96770e1930752a37e9e8052a6ac94d675266be7fcf77c53f328ccb99c482f203"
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
