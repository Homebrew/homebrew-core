class Ord < Formula
  desc "Index, block explorer, and command-line wallet"
  homepage "https://ordinals.com/"
  url "https://github.com/ordinals/ord/archive/refs/tags/0.29.2.tar.gz"
  sha256 "2b6f9d1e3d6ea57d7f2f13316cb1a0e2727366d2202d26198ae188ed7b70500b"
  license "CC0-1.0"
  head "https://github.com/ordinals/ord.git", branch: "master"

  bottle do
    manifest_sha256 "645893a8aa4db98c6cc452d3dc678fa42f7b8f92ea2ce4ef2ffad1086fe789bd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4daed86440f21d840755a65ed4e328443e854f65c1df07f1cfcc35bb24559af7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2debcfe1714242d775964fd596d37001df6028f2ebf48438afd5590a3570c6c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57ed367cb23158f70375e26404ae38a7c123d054a64d89dbf74a66684ba72315"
    sha256 cellar: :any,                 arm64_linux:       "a7e79491b296fb6ffcdcdca5197c5b275e9ce575c5aeaab180f99ea7f38451fe"
    sha256 cellar: :any,                 x86_64_linux:      "70cd6ecc3370776077e881a5acb06c0004442552ff417e97a982cf27566c3158"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")

    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/ord list xx:xx 2>&1", 2)
    assert_match "invalid value 'xx:xx' for '<OUTPOINT>': error parsing TXID", output

    assert_match "ord #{version}", shell_output("#{bin}/ord --version")
  end
end
