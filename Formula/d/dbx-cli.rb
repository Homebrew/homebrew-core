class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.149.tar.gz"
  sha256 "b2a16020d5bb0fade261b56d2c21d6a6b2f15aa03bc9542aa30a00e4c9ed519e"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7e6a312c05088e2dad2799c5f36c948e1f9f0232e60c0355aede211a7cf68b3c"
    sha256 cellar: :any, arm64_golden_gate: "ed4937fcd77353db7d32a3229745befcf204e55b247ae553af9cbcbd40d6e8ad"
    sha256 cellar: :any, arm64_tahoe:       "7bb8b7035753660bcb2bc6d8ef07f4baa5d7f3f1a8b4c42c27c78737452c56df"
    sha256 cellar: :any, arm64_sequoia:     "a6f3ad51a254c50c6d55d08aa3028cc52889d505c168ad0fc7121b635f7da7a0"
    sha256 cellar: :any, arm64_linux:       "446d9a5e9ee2c91cf294ac32dfc34634590048fa59a826b974edb8a267e1e9f1"
    sha256 cellar: :any, x86_64_linux:      "2b49ea913523b33a898ea33ba37b0bbd540c4a94520c5ae2c1da639bb6bc14cc"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "fontconfig"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/dbx-cli", features: "dbx-mcp/os-keyring")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dbx --version")

    output = shell_output("#{bin}/dbx capabilities --json")
    capabilities = JSON.parse(output)
    assert capabilities.key?("directQueryTypes"), "Missing directQueryTypes"
    assert capabilities.key?("bridgeRequiredTypes"), "Missing bridgeRequiredTypes"
    assert capabilities["directQueryTypes"].is_a?(Array), "directQueryTypes should be an array"
  end
end
