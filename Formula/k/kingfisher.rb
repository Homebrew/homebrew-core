class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.21.0.tar.gz"
  sha256 "8e0c8691f2aeff7af3f10c7827e39215485a6e78fcf2b610b4d22be75a76e396"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "9a3909eee1bd8f39a3aac714ed7880ae13666431ed046679d2d0cd0d80efd312"
    sha256 cellar: :any, arm64_golden_gate: "fdc18098aa40f35a7a18d7e43c64929a3acb38b9eb24bed1218c53a80538bda9"
    sha256 cellar: :any, arm64_tahoe:       "ad2e5542f801d040c5091bcd0fe92235d16fefd8970b02dacdf0476945c75b35"
    sha256 cellar: :any, arm64_sequoia:     "538923183c124e6d473c766049dfd0f8ef24ca37d5a042ac7ae6ac0d60fcfc33"
    sha256 cellar: :any, arm64_linux:       "e32bae408daf80199e719d180955029283dab6aa402c9efeed8f049fcad92331"
    sha256 cellar: :any, x86_64_linux:      "a87a0f3c32481056131e1c1a20a2cd3dbdf2646e7a78c7721c163622d83aae4e"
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
