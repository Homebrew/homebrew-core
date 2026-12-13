class Arti < Formula
  desc "Implementation of Tor in Rust"
  homepage "https://gitlab.torproject.org/tpo/core/arti"
  url "https://gitlab.torproject.org/tpo/core/arti/-/archive/arti-v2.9.0/arti-arti-v2.9.0.tar.gz"
  sha256 "57e1cf074f96329ba610906d83cfa954455c4324d11d796e2df9db3bd3548989"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://gitlab.torproject.org/tpo/core/arti.git", branch: "main"

  bottle do
    manifest_sha256 "32e20bbaf2c235d9094864049c258bb716bac4fc3fc590a9516e1baa3625c6c5"
    sha256 cellar: :any, arm64_golden_gate: "512c66e105199560bc56674f41351892bf99937b193d5d45772e5dd30c8b23d9"
    sha256 cellar: :any, arm64_tahoe:       "4b5d889f3d579e5fd049d99eacf1bb768f4b3d2be275fc1310c8830bd454873e"
    sha256 cellar: :any, arm64_sequoia:     "8bc10caf7a6c6419ed4331aa2cc3e7e5a2cd5b6d2863cf68587958696c8b7d89"
    sha256 cellar: :any, arm64_linux:       "3abfd20b03006bab1bd27b5becd7d56eb6131e7b39450c02b443553f1a241da9"
    sha256 cellar: :any, x86_64_linux:      "27c4b0b127d81f5709e2423ad123984957e053d7aa69b34ae548b158e1d87735"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "xz"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4"
  end

  # The test connects to the Tor network
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/arti", features: ["full"])
  end

  test do
    port = free_port
    test_config = testpath/"arti.toml"

    test_config.write <<~TOML
      [proxy]
      socks_listen = #{port}

      [logging]
      console = "info"
    TOML

    assert_match version.to_s, shell_output("#{bin}/arti --version")

    with_test_process(bin/"arti", "proxy", "-c", test_config) do
      sleep 1
      output = shell_output("curl --retry 5 --retry-connrefused -I --socks5-hostname 127.0.0.1:#{port} https://www.example.com")
      assert_match "HTTP/2 200", output
    end
  end
end
