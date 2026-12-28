class Near < Formula
  desc "Human-friendly console utility for interacting with NEAR Protocol"
  homepage "https://near.cli.rs"
  url "https://github.com/near/near-cli-rs/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "e5ceea4659f55749e7d063d9286dafd8ffdc0a98570049f6ae3bbc92d88fd45c"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "5db7367a3118d4ed4395a26b79b27544a3e0270b9099d3273f15cc0f5b3dd7b9"
    sha256 cellar: :any, arm64_golden_gate: "d1975f7a645338dab757103b9fcb10d9743ce42730801735d5f4817ab8c8b62c"
    sha256 cellar: :any, arm64_tahoe:       "d3d03912cfb95a9f9add398b49c0e05f89279064b2bc9c36bd44d66add1b4d7e"
    sha256 cellar: :any, arm64_sequoia:     "40d7cc7af7c45df5b886e1cbafb7be8c269809e70e044a096d78f3367654f640"
    sha256 cellar: :any, arm64_linux:       "4556194ac023524abe323a08bfc17994fff87704426b00928538375d05f8b7b1"
    sha256 cellar: :any, x86_64_linux:      "d6b49caa370ce2ae290e1fdd7589e483ac7ac5e57550ee59be37d6a091e889d5"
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
