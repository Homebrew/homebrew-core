class Comrak < Formula
  desc "CommonMark + GFM compatible Markdown parser and renderer"
  homepage "https://comrak.ee"
  url "https://github.com/kivikakk/comrak/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "0cee20ce9f067ecfc406508fcb2a62d3b66047b0ccdbc4795fd8dd8e9acffa1c"
  license "BSD-2-Clause"
  head "https://github.com/kivikakk/comrak.git", branch: "main"

  bottle do
    manifest_sha256 "d67228b2a4296a8ac81056f3f2d8cd77b7b6ad4511deaaadbda0a0ec3a5c5901"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f42bd0ff5d4ece00294c4db7e7fb814568ab68df186bb9fbb4b78cd6ca4a641c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61f4b199987315936b3f2e9bf4da62399bbbcf884b554bb8d59d9a3fca355929"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5aa2b3c87b3de432f947f6200fef02baa05ef6e9f3fd7c1dbbdb60aa4f5e0cda"
    sha256 cellar: :any,                 arm64_linux:       "4ea8ae9c36366efb57614343720c56f31dd59b3a8475f7b7532d1a41ed725828"
    sha256 cellar: :any,                 x86_64_linux:      "0c810a07a9261981cc4444953c85ebdb06d55f42a5dc75ebd6d0341e7c2ca6a1"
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
