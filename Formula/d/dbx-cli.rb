class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.152.tar.gz"
  sha256 "ad23dfc1787b8e32b637178af07c18017265bcfe3ecf56a7f7f28958426293f1"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "be6d5a68b66807df5bf11d2ab96459910777979c498e8d2eff84995cd276f4ab"
    sha256 cellar: :any, arm64_golden_gate: "bb84797b1a561b2495a9d11cc37eb294839bfa1feeeeba827813e60bcfd209a2"
    sha256 cellar: :any, arm64_tahoe:       "b7607951c12f83ccf537f6d9287347bb94e2e4b875e2a5f502b2097c713ba51c"
    sha256 cellar: :any, arm64_sequoia:     "c774272c01c911f502ce6fb7e0e4899b5a5fc05d24b7ad056ab3cf9b8b1af7d4"
    sha256 cellar: :any, arm64_linux:       "57ae30cecacb4018caff23033ab34b201d9fa8c55715cabfab6678fc294a8c2c"
    sha256 cellar: :any, x86_64_linux:      "aee9768e062e37f7ff91d699a985d4940f6374afa2a5bc01070155afbeaf3219"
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
