class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.25.0.tar.gz"
  sha256 "f54b0eeabc70dde3e4dea5d257f39f7f255f941ae1fa7006c6bb5c8f0a95c5a5"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "485b7aec04b6a61ac33d29e7e2645a675299223fdf6157740d5c1d9466f2f799"
    sha256 cellar: :any, arm64_golden_gate: "5c800a13cab70cd73bfe27f9f6c972e3e6752e34a5f85deae1ace14b2a6a20bd"
    sha256 cellar: :any, arm64_tahoe:       "cbd8823a5a835b14e3e273ed5783cb8c0421c293681798a8f45ddb38472b4c57"
    sha256 cellar: :any, arm64_sequoia:     "fdd28f116c54e877579b865f477b795e6d3b8f18a920fb43fc3090d8f18a6097"
    sha256 cellar: :any, arm64_linux:       "e9af4d71d0b96dbc8f6532c5849b2f4c4ab7864ae3de9d24e1193b100f321adb"
    sha256 cellar: :any, x86_64_linux:      "82222c223d8f96def35ee1df695b33db8aac70e4900bcd192d04e7375e280c31"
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
