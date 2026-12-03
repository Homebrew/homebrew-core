class DbxCli < Formula
  desc "Command-line interface for DBX database connections, schema, and safe queries"
  homepage "https://dbxio.com"
  url "https://github.com/t8y2/dbx/archive/refs/tags/packages-v0.4.148.tar.gz"
  sha256 "d9249d3a57a6c78c47682d0be3e8b8708fcc46495667ac51059ba30afa6000be"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^packages-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "66ea71899559f4bedf11c7491174c515507414c20f0247fb1d79da20d357e6d3"
    sha256 cellar: :any, arm64_golden_gate: "5e3f9c6928145e7d2240dd7ee2617bd91e3809aa0f056a88b95c76e138771b1e"
    sha256 cellar: :any, arm64_tahoe:       "a79b3bc683c88b9216edd200eee48b923bdf833565916d1457a8b993aebf49ef"
    sha256 cellar: :any, arm64_sequoia:     "cec824f18b72847d507d5803545463906b3b83883f22185d1796bade58d687dc"
    sha256 cellar: :any, arm64_linux:       "460fdaa35e50847d9f47cd4d24d63a22572ab72bb8af4344a32ddab3f9591581"
    sha256 cellar: :any, x86_64_linux:      "04640c21ee9f690a73020888aa01ba0556fda8f775c67b406d9e45c5e064f09d"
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
