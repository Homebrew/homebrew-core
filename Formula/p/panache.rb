class Panache < Formula
  desc "Language server, formatter, and linter for Markdown, Quarto, and R Markdown"
  homepage "https://panache.bz"
  url "https://github.com/jolars/panache/archive/refs/tags/v3.21.0.tar.gz"
  sha256 "8131b25c61652b58f253121d64a56556083ce1abd6b4ca345fe66f853b07d86b"
  license "MIT"
  head "https://github.com/jolars/panache.git", branch: "main"

  bottle do
    manifest_sha256 "a67e921d1efc7066e17850c722c7173cbaf3bd514e5fc0025599b62f92f4c448"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfb0a0c4df499d7f5fd6ddde4e566cc1aaab52b594226c1e0e26035eb1e35f4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af0a7171fa4161cce55a61088bcb90ae402f5995060380d85069faaa38c64057"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56d85c75eb11864718b3132575a81f815885d89ce68eec1eb1e44b92bb263bad"
    sha256 cellar: :any,                 arm64_linux:       "9612cced1271e414114efcf19bd978930769a21798634cbec02e8e98df690540"
    sha256 cellar: :any,                 x86_64_linux:      "a71532fc0727b851038927e4e9b49f7fa1971ca71826a5acfb9e78369c51ceb4"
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
    input = <<~MARKDOWN
      # Heading

      * one
      * two
    MARKDOWN

    output = pipe_output("#{bin}/panache format -", input)
    assert_match "- one", output
    assert_match "- two", output
  end
end
