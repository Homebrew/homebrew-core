class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.156.tar.gz"
  sha256 "1ac11373bde7daecee378394f5a8ba61b20d9409e60a446a643aa3d8c9e60bfa"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "255a250453aa0ca7cae3c46343470bcb786bf0479b399a5ed94daed51ed56bec"
    sha256 cellar: :any, arm64_golden_gate: "f41e5ba8a6437e3fc1be94c9d3be64a5804de3153307a46ccb70b2b748beab81"
    sha256 cellar: :any, arm64_tahoe:       "018b600ae799223ed87512b99831552568445d88819845bae694d4d08e548348"
    sha256 cellar: :any, arm64_sequoia:     "0cd0faf7f341700f571b6c98a2f558a88562ced609950cba6e30ce6b38bb1328"
    sha256 cellar: :any, arm64_linux:       "a11fc0e3632757858dc1c4a982d68cc2ad02f184bff18ff73f6253002abc9e60"
    sha256 cellar: :any, x86_64_linux:      "6731e37a5d17d0c808401ddffd501df803eefd88a3be450a05651e6605138b83"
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
