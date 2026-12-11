class Proxelar < Formula
  desc "Man-in-the-Middle proxy for HTTP/HTTPS traffic"
  homepage "https://proxelar.micheletti.io"
  url "https://github.com/emanuele-em/proxelar/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "7d4679ac9f23f5a12d2e9b63f224e97fdb4e2d11b844a7949ff1c6d757dd40d0"
  license "MIT"

  bottle do
    manifest_sha256 "b41391f6480111d956a6a3943f63d7e3430bc125b2fbb02703c011a866a142f3"
    sha256 cellar: :any, arm64_golden_gate: "3d2c8577f192083d7b09ae146983203ca340633736710e5fff2bbb4d590ac655"
    sha256 cellar: :any, arm64_tahoe:       "2873c233030aab8fcb3d52df3ab2ffa22f131199fb30282b90774de01d12fa7a"
    sha256 cellar: :any, arm64_sequoia:     "783f74dbb0c343e4011de450b6dd187c02c88c79183f3476adfa0a7b999d2660"
    sha256 cellar: :any, arm64_linux:       "a271a03b602405e8664512324286c95d7e858b57b67f0df4b5182abc59a78f1d"
    sha256 cellar: :any, x86_64_linux:      "d20922cfa614bcbfc8d199a070fb7666e5602c931114a2703da5261a99fe2016"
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
