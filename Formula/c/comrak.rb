class Comrak < Formula
  desc "CommonMark + GFM compatible Markdown parser and renderer"
  homepage "https://comrak.ee"
  url "https://github.com/kivikakk/comrak/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "d0c29b4f1d8209656fced1e3c8859367c245a9729e4fef3ff1fb081c196de2c3"
  license "BSD-2-Clause"
  head "https://github.com/kivikakk/comrak.git", branch: "main"

  bottle do
    manifest_sha256 "28e32b8ba2e7dcbe0654d70c59737933008d5239cc35ae829e1e9821f701fe77"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61633ab9c26383fe3a74b03c25394858d64db3b72fa0f19a4fa9a57d2ed169dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d558cb662afcb2d9bfbf7f700e51ce8361f5dd73fa6696d3399a1b26764d78f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6d6cee423a32de7e1ab8e578e55c7fce5fba2711ef9a7000b08a9a02df301bd"
    sha256 cellar: :any,                 arm64_linux:       "d3202a5f0c574fbf56e078e26b72aaafc7877dfa95ebff149214252878955dd7"
    sha256 cellar: :any,                 x86_64_linux:      "cccfa23509207b1953750dbbd3fa4306dc0ee2a8982f614a3c5d62bee85c92a7"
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
