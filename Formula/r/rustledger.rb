class Rustledger < Formula
  desc "Fast, pure Rust implementation of Beancount double-entry accounting"
  homepage "https://rustledger.github.io"
  url "https://github.com/rustledger/rustledger/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "b6c0de19c9a3963a1811dab5668d50e69b35dd1828041dc050f93bc17e25f962"
  license "GPL-3.0-only"
  head "https://github.com/rustledger/rustledger.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b955c9eb845e7eae458e77f37a65b526dcbc97f67567f0e077430a6841073e9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95a640a3531584d33f0305719cc4377515b9e9bf8850795177d7962df809a88c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4672e50134a823747e4205b2a753d160a7fd79aaf36f7ffdc287fb13cb742cb5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fed19807aa1ab20ec9d88ec1f10f32a65e41a77b22e56a0d3681d5bb67cd5abd"
    sha256 cellar: :any,                 arm64_linux:       "5b678dbf23500616c95a6fa9101b7f69d2a7b982edc1436ac354bf7aa06dd742"
    sha256 cellar: :any,                 x86_64_linux:      "748db0a9c877035530f900bd9cf43f392d2fe36ef597484dc9ee0fed1ac96335"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/rustledger")
    system "cargo", "install", *std_cargo_args(path: "crates/rustledger-lsp")

    generate_completions_from_executable(bin/"rledger", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rledger --version")

    (testpath/"test.beancount").write <<~BEANCOUNT
      option "operating_currency" "USD"

      2024-01-01 open Assets:Bank:Checking USD
      2024-01-01 open Expenses:Food USD
      2024-01-01 open Equity:Opening-Balances USD

      2024-01-01 * "Opening Balance"
        Assets:Bank:Checking  1000.00 USD
        Equity:Opening-Balances

      2024-01-15 * "Grocery Store" "Weekly groceries"
        Expenses:Food  50.00 USD
        Assets:Bank:Checking
    BEANCOUNT

    system bin/"rledger", "check", testpath/"test.beancount"

    output = shell_output("#{bin}/rledger query #{testpath}/test.beancount \"SELECT account, sum(position)\"")
    assert_match "Assets:Bank:Checking", output
  end
end
