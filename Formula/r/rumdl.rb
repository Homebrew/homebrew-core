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
    manifest_sha256 "4044607d202cb6012a75236a60833595a71586236061440e27feabf3b52d3d0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8c5883c034e92e9166e9612a9baec926a1968687fb93c24422c3a10922d9e18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b0f20540c3632660be23fd6d71dbe0c9b620404693396b2cd638a0e51560ad99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4965f6e4594cfff38fbfe805aa9b6e676172ad60f85b5658cf13735529dd09b7"
    sha256 cellar: :any,                 arm64_linux:       "cf60e8d953e95ab995d6e478942189685c1fa9849a8fac307a04bdc820290c5e"
    sha256 cellar: :any,                 x86_64_linux:      "56dc37b7c7e852a91740df114fbf6ae6ec06c6356903838839ae390d3bf6c21f"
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
