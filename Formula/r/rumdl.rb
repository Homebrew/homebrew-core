class Rumdl < Formula
  desc "Markdown Linter and Formatter written in Rust"
  homepage "https://github.com/rvben/rumdl"
  url "https://github.com/rvben/rumdl/archive/refs/tags/v0.3.10.tar.gz"
  sha256 "3794a92e182970505528cbdbac0a172a4d293cb6c1483fdc9c7f6efb7795594d"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c6f9abbdd3ddda2081fa153260b4ce971bd7ed55095b8687d621e6e5a0b336dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ebde642316c91a8c472a0c1a8bfd9b3c230314c02ce98ef2049c184292ab5ea0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74e2c983e1363cb7e49ce98b2e83cb80b9316381173c9ee85654adae81d2c857"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58dcc67d0dffd80080daedcf3bdff63874a254908ae438da9b34569e9d1a4b71"
    sha256 cellar: :any,                 arm64_linux:       "2517e54a77ecea5eadddeaa63938fd4578869ac22a6d07b19a7c2ea6deb769a7"
    sha256 cellar: :any,                 x86_64_linux:      "bd0fd5e57be9bc2ee758c67ee872f4543b5971754667ac9913655bed7f00268d"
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
