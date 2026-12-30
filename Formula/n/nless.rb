class Nless < Formula
  desc "TUI pager for exploring and analyzing tabular data"
  homepage "https://github.com/mpryor/nless"
  url "https://github.com/mpryor/nless/archive/refs/tags/2.4.0.tar.gz"
  sha256 "39877d5838d3d0fb61cbc7c369fb4455dbc0a164bc899d11270ea32c2fe52f90"
  license "MIT"
  head "https://github.com/mpryor/nless.git", branch: "main"

  bottle do
    manifest_sha256 "97173fff0f6cf91a60aa6d1013c86a7dbe0e5cf9fc28341367b1269d16023f43"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6d47f2d16557fb2fc315b96972c30c33f2f977664ca7c7ff0a670a16cc8809c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "45d5bc9b8277059cdfb52ee6ddabf12094531232d3917d9752fb958c9dd19daa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb874341ecc69a1a8a132aad800531edb3ad1bc8cbd31498f53b7cfce9470b34"
    sha256 cellar: :any,                 arm64_linux:       "b22ee4859a55cdcb69fa70abcda4820926a96a534a566e8991578e6b62194483"
    sha256 cellar: :any,                 x86_64_linux:      "adfeea9de00b5bd7d8e305d2b808bb13e15a9248907576d435ea9aad1cd242cb"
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
