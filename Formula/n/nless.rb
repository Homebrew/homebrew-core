class Nless < Formula
  desc "TUI pager for exploring and analyzing tabular data"
  homepage "https://github.com/mpryor/nless"
  url "https://github.com/mpryor/nless/archive/refs/tags/2.2.1.tar.gz"
  sha256 "7e1fa11be3c5ebb71a3cf140281fdcee84bc4d1393d3490c7d5b2e37df75935c"
  license "MIT"
  head "https://github.com/mpryor/nless.git", branch: "main"

  bottle do
    manifest_sha256 "3cef4d6a847e7eaa8399f22735864cacc0c6a57cdce21d67b51b82fd08f5e5f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "949e17f2d6d9390e65710ac3fb734a3480d27dbf8a4e5e0753e75490d38aefda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54f4b3e2744dcb6ef51682ddd2a583fb0e9c1ef0bc31b0e22e466267028a9d7f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73ad62cd6f1be8356ec3b840f094c1bbe955b596ce016cdd8c6af79ecf44dba7"
    sha256 cellar: :any,                 arm64_linux:       "4a2c956eddd73601e987d9fc20ec536b43b54e00efed1338e2270d8da855aa82"
    sha256 cellar: :any,                 x86_64_linux:      "39de99d5526f4e5ae0395fa1cf52876c9e20649cf228a02213612b847e11469e"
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
    assert_match version.to_s, shell_output("#{bin}/nless --version")

    (testpath/"orders.csv").write <<~CSV
      id,status
      1,shipped
      2,pending
      3,shipped
    CSV
    output = shell_output("#{bin}/nless --no-tui -f status=shipped #{testpath}/orders.csv")
    assert_equal %w[id,status 1,shipped 3,shipped], output.lines(chomp: true)
  end
end
