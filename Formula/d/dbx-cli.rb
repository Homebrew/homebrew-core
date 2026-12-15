class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.153.tar.gz"
  sha256 "ea4efd76916128b6976992d87a4cc7dd3bf6853087ce5b406e574c19e3ef1414"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d701868eed00c28b820a95267a9a7f565b353f49f7a44d5a6d6a200e83beca63"
    sha256 cellar: :any, arm64_golden_gate: "332140bef0306398c59a26641f6d0736996a66118940efbd361c969dca03a533"
    sha256 cellar: :any, arm64_tahoe:       "990aa6b16465bd451133e7e42134ccd03bfefdae3969c56271a2a78e0451a7e7"
    sha256 cellar: :any, arm64_sequoia:     "3b1358df5edc9c45d59fb008e9d8a65549d01389752c8d527cb00142f1c7a300"
    sha256 cellar: :any, arm64_linux:       "016782697b4c1a7f684cede20577a094592d7ef4ca8d3fb86c9d414678476179"
    sha256 cellar: :any, x86_64_linux:      "cb96bc705f6b3b55a4691935e81cc5585903b86ea5b9e3172381de4552fab0de"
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
