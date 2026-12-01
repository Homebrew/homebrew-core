class TyposCli < Formula
  desc "Source code spell checker"
  homepage "https://github.com/crate-ci/typos"
  url "https://github.com/crate-ci/typos/archive/refs/tags/v1.53.0.tar.gz"
  sha256 "ff47281e0ca32edd8489910d5e34c74236b65ccb271acc5f92c7d32eff8012a4"
  license any_of: ["Apache-2.0", "MIT"]

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "38d6e0acaee6ecd8877261381f1fa1cd933bc3976594a696be75a8a587e37820"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a59b4b8b506f79ee20162d651db2f4c71aa53e20818d935f6f9d8b6dc5a173ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec466231ff8e95f0efd66f90b1aee285c7eac7d2221f832db9f65aa993cdbe27"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed4063f8e15ff1310fc899a607b020cf6c6088097fd9373c9051bcb7c8406d68"
    sha256 cellar: :any,                 arm64_linux:       "2bc286dce5eda62eae31d17e00e82af5511a1ebd067c1626632d25de06da1621"
    sha256 cellar: :any,                 x86_64_linux:      "5d7741624fdec92afdfc71f6f361e1b8ed2c7e46c3ecd103bb74b835363b2e4c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/typos-cli")
  end

  test do
    assert_match "error: `teh` should be `the`", pipe_output("#{bin}/typos -", "teh", 2)
    assert_empty pipe_output("#{bin}/typos -", "the")
  end
end
