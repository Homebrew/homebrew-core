class Panache < Formula
  desc "Language server, formatter, and linter for Markdown, Quarto, and R Markdown"
  homepage "https://panache.bz"
  url "https://github.com/jolars/panache/archive/refs/tags/v3.21.1.tar.gz"
  sha256 "b4ceb88d32e806f2e7f16a5ed56943bedff2b8d4fcd0234c7b231d70989c45fe"
  license "MIT"
  head "https://github.com/jolars/panache.git", branch: "main"

  bottle do
    manifest_sha256 "d77462312e698d05bc9f0b432a65c66036cecac692ffafaaaf799efb347738c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab5c09023a0cd3c0e42a12b9bf593e2f730142f95019bb7b13fd9fad6ec3ce50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "337eb2a3af624d65ddb118db7de97588a2a15774e1c119b36f064a0336da9cd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bd718f1b9714fd080771a7e0423710c8ee9a7ef7c5e401016387ffba0c7d4b63"
    sha256 cellar: :any,                 arm64_linux:       "4849238b76d869cfcf7a146e230d082a89f1e7dab8d11e4c0ae59ad7bb511b2b"
    sha256 cellar: :any,                 x86_64_linux:      "4b28fe03a1f890f451f6420eae958771ed8e9dbf73997eb467f7428c763249df"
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
