class Near < Formula
  desc "Human-friendly console utility for interacting with NEAR Protocol"
  homepage "https://near.cli.rs"
  url "https://github.com/near/near-cli-rs/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "3db5562599e8df3df4f8de8e007391bdb7b2327501213846efc8a9a53afcf4c3"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "a536207392ccd4387004665c6f113e729bb8bc39139b4526a02b52ebb356e677"
    sha256 cellar: :any, arm64_golden_gate: "2582790dbcceccda3525bc57d207f29858f2bf9fe2f45ab7dceaa8cb32f0645c"
    sha256 cellar: :any, arm64_tahoe:       "7c3446af32288547a1c4bb0e70910b9a70e6db2e0a6f67a7ca3d0ea33280d23e"
    sha256 cellar: :any, arm64_sequoia:     "d5a9ef4cdf6a5abfcb0a4a1a1e9f899833035a8d302a317e5f5d451c96170c59"
    sha256 cellar: :any, arm64_linux:       "3a06dd0ff0ffb6bdfa62d53a9c523fde181791610a5c147742e336aa153b3671"
    sha256 cellar: :any, x86_64_linux:      "820e4354fdfbf0e8aa58b6200374c0282ea6c2a4b278b72b4622b81e2ef23c22"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "systemd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    features = "ledger,ledger-ble,inspect_contract,verify_contract"
    system "cargo", "install", "--no-default-features", *std_cargo_args(features:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/near --version")
    connections = shell_output("#{bin}/near config show-connections 2>&1")
    assert_match "[network_connection.mainnet]", connections
    assert_match "[network_connection.testnet]", connections
  end
end
