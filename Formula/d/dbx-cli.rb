class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.155.tar.gz"
  sha256 "7040a6d96dc84bc6ac3f3a5987de9a4e48ccc205e5f9c2baffbae8b59fe91beb"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ecbf83d7a89737f62212ac7a6ff2e2a117401ca19244f04a06386417d7f00640"
    sha256 cellar: :any, arm64_golden_gate: "1af92c656e985962f009bc04fd6d0840ee632dc393c34a2730dc7efe4ccd4a7b"
    sha256 cellar: :any, arm64_tahoe:       "72f07aa06ec95bb2c60f8b10452e03c98b0a3c00e350273dde2a064bf988467f"
    sha256 cellar: :any, arm64_sequoia:     "d1b040def5f7caca4f9f577f165585b6eb9480cdae71094216004c5badb266c1"
    sha256 cellar: :any, arm64_linux:       "608bfffa60c0af19ebff08056bee86d7b7fb06d92040d43d796df6365269a393"
    sha256 cellar: :any, x86_64_linux:      "c1fdfa535e8df18b42123ef59c1d45d4f572766881cd885feebc14f61a5f0323"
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
