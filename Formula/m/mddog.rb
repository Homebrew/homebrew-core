class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v1.15.2.tar.gz"
  sha256 "29b9605c9e82c85bf9382070f0f2e242fd17797b4de3f393000f0c83b1010c54"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "52b1e80f7e04a6a993f2103aea296d06ac3046ab37cc13a6b51025829908b8ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b319dd14d9bae09b340c97e49156b6100c65c016d0428eabe514839068db84ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19e282138cb8575bf2c5d8fea279f6c8566a8517c336a8cf65b32cf4036dc8b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00d1c8d146f440888fb256a56c117bbc57adb33702dc050404b56b83a9bd6aec"
    sha256 cellar: :any,                 arm64_linux:       "0581c87ca9f820eb4092a794d2847193cd942560a3b0f407c649c384041e9d43"
    sha256 cellar: :any,                 x86_64_linux:      "7e9f5d153533caf1323f45872fb68630d99e87854fd2f270b958b015e9364920"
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
    assert_match version.to_s, shell_output("#{bin}/mdd --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello

      Some *text* and `code`.

      | a | b |
      |---|---|
      | 1 | 2 |
    MARKDOWN

    system bin/"mdd", "--render", testpath/"out.png", "--cols", "40", "--rows", "10",
                      "--theme", "light", testpath/"test.md"
    assert_equal "\x89PNG".b, File.binread(testpath/"out.png", 4)
  end
end
