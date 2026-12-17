class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.23.0.tar.gz"
  sha256 "196a49511e46ad2854dc68e91a16f9044abb1c11d09b99c13896b34427ca0320"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "00221f00c19a658893290b5bf6fce540bfa63ad7e0bb51028971722bb0d92471"
    sha256 cellar: :any, arm64_golden_gate: "177ab1bed2b864d73be99f63a44d01fb479363131da6ea3bdfaf61c3975888d1"
    sha256 cellar: :any, arm64_tahoe:       "2de23b09a413e0c9a36b3c27c93f3a6d678e190a5112804808dae644ae30b942"
    sha256 cellar: :any, arm64_sequoia:     "5dbc12e8bae4f78baab6f3db2df80944bcae50e7462df78a01c8a19a8a62c003"
    sha256 cellar: :any, arm64_linux:       "c1fbc244a7423f925f3f3086000ea0b402bed8624f752d81d31ee34b65c4e4c1"
    sha256 cellar: :any, x86_64_linux:      "beccef7b0c48a064069baf4d40b1da1f350dbc8b4eb46e4e0d47d3d69a562e98"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "vectorscan" => :build # kingfisher-vectorscan uses static library
  depends_on "aws-lc"

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["AWS_LC_SYS_USE_SYSTEM"] = "1"
    ENV["HYPERSCAN_ROOT"] = formula_opt_prefix("vectorscan")
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    args = ["--features=system-alloc"] if OS.mac?
    system "cargo", "install", *args, *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/kingfisher scan --git-url https://github.com/homebrew/.github")
    assert_match "|Findings....................: 0", output
  end
end
