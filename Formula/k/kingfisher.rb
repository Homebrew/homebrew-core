class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.26.0.tar.gz"
  sha256 "46a49725ebee9a3479d881919fdac2638edd178ded52d1d3927725bed2f4d3e2"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "cbc5b64fc3ec26837efa76b34162d475f3f06cbf596ac531961c9680ccec7a95"
    sha256 cellar: :any, arm64_golden_gate: "3ff740e47556e291d6e60e3ea049f49afefb93458c1e8b69396c6b2b93841d6c"
    sha256 cellar: :any, arm64_tahoe:       "94600f29b360f032696b48957633a79cb287a6c5d9d22cb2af6113a96b6f2137"
    sha256 cellar: :any, arm64_sequoia:     "3f17eb0e5f4bead792f375b64160496de84b48a7aa66b84c98d9cec792a433ec"
    sha256 cellar: :any, arm64_linux:       "da553099b20f7431fcb040fad8d13d6d4778a5528f02249364e8d0f919fc926b"
    sha256 cellar: :any, x86_64_linux:      "de465acce61095242533ecb8f1f5932181d2f44e8cf120203daccb5832bd0a8f"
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
