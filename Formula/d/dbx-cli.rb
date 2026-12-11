class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.151.tar.gz"
  sha256 "9c8e25f215abc7759867b03eb96ae7a456106e34265f29213ddfe5d8521cb59f"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "939bf72218bc77813214ba7d9978c8295b2011b7e246142f6176f4617030db80"
    sha256 cellar: :any, arm64_golden_gate: "c812f5fe6fc762732549368afb9e4ca5a57c4ff63806fa3e3e3da38dcddcdf0a"
    sha256 cellar: :any, arm64_tahoe:       "72c9f130fbe796bb513ed22ae05352d7e79ab1cb22500b416aa68e18f1a4c2ec"
    sha256 cellar: :any, arm64_sequoia:     "4f77927bb2b3fc0a1895b715fd35dcae59a66f6c3a8e8af792f4ee5bf344a0ba"
    sha256 cellar: :any, arm64_linux:       "b2c26a6034019a44a80583fd5835f1401f8457a54ecd61b83ac3b35d6f4668ae"
    sha256 cellar: :any, x86_64_linux:      "5736c301c90bf17820ead87f0b666e8c330c5836043ca2fe47b6de5acc0eeef1"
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
