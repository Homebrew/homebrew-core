class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.154.tar.gz"
  sha256 "eefb5297ae9076de97cbc0d5f752a0175eee9b81aeb8ed683ff5d25bcc03c50d"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1e960e810aa1be875b0f8c4c4ccdc7a7c2bf0df77fcfdcdfa65c9e9f0849b592"
    sha256 cellar: :any, arm64_golden_gate: "c78ae50647022883ede1fea4c9a073db26f6f01ddec7b8bf1331f2c75c8eac66"
    sha256 cellar: :any, arm64_tahoe:       "073e9715558c0d1a503b7a32028b49548d1c6158bd459c05ad3f648354ed8f7c"
    sha256 cellar: :any, arm64_sequoia:     "16f918554286fb6360bb5c620cdc30f74f644874c818c638442158b6053db27e"
    sha256 cellar: :any, arm64_linux:       "2f275672b60d1901995f46eb2364c08aa4cb6d442d398c5530492fc624b57d73"
    sha256 cellar: :any, x86_64_linux:      "c56c2da958d62a079c564a24edaef12a8244daff9cac6bf24175488ecf31ec3f"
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
