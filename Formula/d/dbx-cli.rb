class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.150.tar.gz"
  sha256 "961dcc877cfcde275ab52ba5edc54aed81855424a8a44c83faec6a8c84d6e333"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5f6e0c05b0c255c5fac9ffb8c77d077448f1c6437436152ef147601fca1e5677"
    sha256 cellar: :any, arm64_golden_gate: "bbdb8a6554ba0ad49f893198d64a0ab9892f4032a4c65ac7b9eec8a394ad6cc2"
    sha256 cellar: :any, arm64_tahoe:       "a4f642abaafef19a9d49efd630d646011be798753d814d413ea6582950609263"
    sha256 cellar: :any, arm64_sequoia:     "373dcb62b9830f0f6c6f447d411adbcff880391a16a72f1207c816fd571fae8f"
    sha256 cellar: :any, arm64_linux:       "0febe68bfe175d22af038ac7695a6a67abac3789ea4ea11e128781c2adb934a9"
    sha256 cellar: :any, x86_64_linux:      "9875a40bb8cdee64951bde88f3c5441ed4619bc35b15d1755bdf8900fa6b865c"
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
