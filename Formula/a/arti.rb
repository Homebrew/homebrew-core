class Arti < Formula
  desc "Implementation of Tor in Rust"
  homepage "https://gitlab.torproject.org/tpo/core/arti"
  url "https://gitlab.torproject.org/tpo/core/arti/-/archive/arti-v2.9.0/arti-arti-v2.9.0.tar.gz"
  sha256 "57e1cf074f96329ba610906d83cfa954455c4324d11d796e2df9db3bd3548989"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://gitlab.torproject.org/tpo/core/arti.git", branch: "main"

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
