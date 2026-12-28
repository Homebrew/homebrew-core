class Nless < Formula
  desc "TUI pager for exploring and analyzing tabular data"
  homepage "https://github.com/mpryor/nless"
  url "https://github.com/mpryor/nless/archive/refs/tags/2.3.0.tar.gz"
  sha256 "343daa5e8680fbaa29a35b19fce679f0e9f714bae8732881fa09f9d261e1227c"
  license "MIT"
  head "https://github.com/mpryor/nless.git", branch: "main"

  bottle do
    manifest_sha256 "67abb2d93c7e8701b8ca668f61db4d8282aeaf79a27dad4e585939944c180977"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d15261263162063c02f43b88a2058be1a10f140cbc5442010d86f3a9817e324"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1429ef5aba6ef22b1b6e912911053bcff3bfec4997d2b970c94662a73f97e5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5772789d9f72f3de67953e3d2c85f3a2202ed49b800999a3d66c6e439db91ede"
    sha256 cellar: :any,                 arm64_linux:       "7bd8bcbb985643a4a290b97836c613ba3b8110583bee5afd12092f0b2bf596f2"
    sha256 cellar: :any,                 x86_64_linux:      "172e5827b15854c2981c678a1e7c77662c503632a42cbfdf73e878843389243f"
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
