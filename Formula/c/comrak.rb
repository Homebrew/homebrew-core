class Comrak < Formula
  desc "CommonMark + GFM compatible Markdown parser and renderer"
  homepage "https://comrak.ee"
  url "https://github.com/kivikakk/comrak/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "3987c0f16bd07f5dc1aaf7744f8a2190e2320892070dcd03f2c130dc51fc7129"
  license "BSD-2-Clause"
  head "https://github.com/kivikakk/comrak.git", branch: "main"

  bottle do
    manifest_sha256 "591ea464a2bb0a04663ddbefb858c0787dbe5de67080dd717b09ce77d57a50a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6842b7ccaa93158e29f783f44a293f5fe6b6d70a61ab1ce5a0fdbf8ed326532f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac30c1bf559598549d750bada2b473e7522b11103a84bc83e86ee2e2118e1b3a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "16b707739732bbf734c7dcd5ee82167fb330c30b4fa0d460032fbb9096d613cd"
    sha256 cellar: :any,                 arm64_linux:       "240f29079c240c355eea849b699d65de1a50e6d18e181b638eb833f9dbfbac05"
    sha256 cellar: :any,                 x86_64_linux:      "24bf936a61bbfe1c16f7a75049c49dd765fd969882508565b3deeb6ab7b1847c"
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
    assert_match version.to_s, shell_output("#{bin}/comrak --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello, World!

      This is a test of the **comrak** Markdown parser.
    MARKDOWN

    output = shell_output("#{bin}/comrak test.md")
    assert_match "<h1>Hello, World!</h1>", output
    assert_match "<p>This is a test of the <strong>comrak</strong> Markdown parser.</p>", output
  end
end
