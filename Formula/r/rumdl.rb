class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "db94d3c08164f31d8fa05c993f5a24ec34b4ef4fa96e5f4bef8e2d19a3872d7a"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ea84d964b5e188e71df4b44678e03b9edd960eb27f5aae8498993282830c2b5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3a99c14825faedb74cfc5ea0d7ea084d07cb0635dae2b4edafb6a6d4b975fa27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c26751f4edda4d19130b2742463220ecd2417b989af6ea725c3643cbfa42320"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d66dbc41adf1ca36c108719dc3f561fbbede2e1f4c9314b0912efbc719f793ba"
    sha256 cellar: :any,                 arm64_linux:       "012ebf125223bfb904f4a1b0efe9d8f7559e4439c6fc0dbae06de16f9cb14fa6"
    sha256 cellar: :any,                 x86_64_linux:      "819945ad7f9191adc17531a09534bef9d7fb9eaf8c8c871ca1740e4c3a3708a2"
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
