class Proxelar < Formula
  desc "Man-in-the-Middle proxy for HTTP/HTTPS traffic"
  homepage "https://proxelar.micheletti.io"
  url "https://github.com/emanuele-em/proxelar/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "d3ef73e58b51390d451cff33145af25d579a685d29900c3e77c4a0e4584f16e3"
  license "MIT"

  bottle do
    manifest_sha256 "08e2d68e5447e98200da14b5dd2fb3214ccc2650b0bd93244f171d8138374cb9"
    sha256 cellar: :any, arm64_golden_gate: "bc4349720b66d74b1608c675c133c44bed80df5172525f12a23c39a725309cd5"
    sha256 cellar: :any, arm64_tahoe:       "d483db04d4cc04e96f4ad3348499ffc7ee7184c191facfd9430dc6df3b45c7a6"
    sha256 cellar: :any, arm64_sequoia:     "1118d1a6696623ee3ba27a10327efa3e0eaf492e85a7b039074c851c6ab52b84"
    sha256 cellar: :any, arm64_linux:       "413e3a11c266d2e0402be8d084bd4a5fd8886630298b2868c7f0f4172f9a815d"
    sha256 cellar: :any, x86_64_linux:      "cdbcb6903d9f50030efe28f34edb19a84c35fe5c01757b9e6dad57367c384488"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "lua"
  depends_on "openssl@4"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    features = ["scripting"]
    inreplace "proxyapi/Cargo.toml", "lua54", "lua55" # Allow bindings for the latest Lua version
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "proxelar-cli", features:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/proxelar --version")

    port = free_port
    with_test_process(bin/"proxelar", "--interface", "terminal", "--port", port.to_s, "--ca-dir", testpath) do
      sleep 2
      output = shell_output("curl --silent --max-time 5 --proxy http://127.0.0.1:#{port} http://example.com/")
      assert_match "Example Domain", output
    end
  end
end
