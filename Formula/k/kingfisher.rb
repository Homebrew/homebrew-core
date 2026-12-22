class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.24.0.tar.gz"
  sha256 "1389e46476c182b96c6f3cc6bca148687c4bc87e3301a2f0950fa3ab018bc2c3"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "dbb515b23e3fd304748afa0cb70a1d918c368f29003ec21d49380380246e8e84"
    sha256 cellar: :any, arm64_golden_gate: "ad6580ac47d743e93d2670cbf3d28d787d2d491453d7e67b163166cc47b5fa1b"
    sha256 cellar: :any, arm64_tahoe:       "219ea8f7f62a7ee3e926482232c9b287e04f52a063dea6533588fd05f35c1fbb"
    sha256 cellar: :any, arm64_sequoia:     "f3a58ca2cb86cc82e8aaa60138121f0f1eee6fadddbd7ffe53211d01a0dbe2db"
    sha256 cellar: :any, arm64_linux:       "cb1473466ea52aab4838064658f4d117fb1dfa38d95c8a84fbcc3c99654a467d"
    sha256 cellar: :any, x86_64_linux:      "fbb2f858c3f8894e491a5f66a66ba00f796e552bc76d69100e7f4c3bc06889fe"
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
