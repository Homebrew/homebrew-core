class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "e2993677f723cb4f9cc35fc75572746dee43c58bf09f86b0bb691f691d61d046"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "04a22f07777a80b20d688060af0dbed0c3415839b2f220340b667bfd5c05cb3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ebbd657ca2732e2fbfdc2a80945b269bf2195ecf1775fc06aafecbf20563bdfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b741b84770788c015799cf6e471d564e1b39e7f59bfef4a19149163bc7226b05"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4984658341576755e66c5c51384988cc6e272e43d7b18fa0889c125896b6241"
    sha256 cellar: :any,                 arm64_linux:       "3dc47f669493142d7c356ad0cb2d90d774223aee530cb312e2a102ac28a0f77b"
    sha256 cellar: :any,                 x86_64_linux:      "f2d2c3d5a068afee48709cda44520102a3d0694fb7c7101c1fa2937e06bb047e"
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
