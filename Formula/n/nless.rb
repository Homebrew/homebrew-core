class Nless < Formula
  desc "TUI pager for exploring and analyzing tabular data"
  homepage "https://github.com/mpryor/nless"
  url "https://github.com/mpryor/nless/archive/refs/tags/2.2.0.tar.gz"
  sha256 "8c6c58e446c2d6e35b195c1edff7ce7a908fc91ab3a87bd07286fe9841074627"
  license "MIT"
  head "https://github.com/mpryor/nless.git", branch: "main"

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
