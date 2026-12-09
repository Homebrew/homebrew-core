class Panache < Formula
  desc "Language server, formatter, and linter for Markdown, Quarto, and R Markdown"
  homepage "https://panache.bz"
  url "https://github.com/jolars/panache/archive/refs/tags/v3.20.1.tar.gz"
  sha256 "57a597b0be97cb947d816d7bd19749dddf1264271ce04c0d68181068fad06062"
  license "MIT"
  head "https://github.com/jolars/panache.git", branch: "main"

  bottle do
    manifest_sha256 "3f1b7fcb91943eff308a65aab722ae1e22339ba34e3c4d2d118f95ee33925162"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b0c5e23aa5fa2f1f9ee4fee87bffccd4c95e4435c1c573655d955f15f86dc893"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41501c9e5658cbe87378334b1310d41a658b1c70a04f9c3d84560b152637cf94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e44075fb93d63b66bee23b6c2ee8d65be9bbc599adb2c2a70101de6421316702"
    sha256 cellar: :any,                 arm64_linux:       "93b0984403996dcc02c695ce108614522cb0ef5c339539ad3cb7ace44a91d6fd"
    sha256 cellar: :any,                 x86_64_linux:      "b2ca793df188170792756d3773fec719589cb74976328506995ea9d11bf329c6"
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
