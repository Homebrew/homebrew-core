class Nless < Formula
  desc "TUI pager for exploring and analyzing tabular data"
  homepage "https://github.com/mpryor/nless"
  url "https://github.com/mpryor/nless/archive/refs/tags/2.3.0.tar.gz"
  sha256 "343daa5e8680fbaa29a35b19fce679f0e9f714bae8732881fa09f9d261e1227c"
  license "MIT"
  head "https://github.com/mpryor/nless.git", branch: "main"

  bottle do
    manifest_sha256 "1f3697256ea9fc0ce1a41504bcf13323e1cf526de915357820b5a4be7f3e886c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37f790aa45a83e7d02362f44e20f6b90e485f1f3e372e790b987e08ae2c17a9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f9f89f05e331b78c21c70ffaad23c15f28340ce97234b4d280547fbbd00148b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72945e88e8b5489d7decbfc755d861f3c17ca88d8762400b82da19a3133e82b2"
    sha256 cellar: :any,                 arm64_linux:       "bb73d115a18a0b2ac6c9f918c7e9626f2bb08ce2acee21537465a838b4c58c59"
    sha256 cellar: :any,                 x86_64_linux:      "fa05907ed9542efd06b28a35d98727e060f2f0fa76f08abef4add1147eb21987"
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
