class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.2/sdrmm-2.5.2-src.tar.gz"
  sha256 "d02216d4c8ed46b946caf0e28da3e8da0c9916d9586e3c4d57d8bf41e3c93ca5"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "1da88be814bb4d5e1951fc670b993f974cff093184c113194d6cf86d9ddbb6f0"
    sha256 cellar: :any, arm64_golden_gate: "bcf8b097f2cc428fe9d1306c8fa2da8a22007a55ba41ffeba469542014201154"
    sha256 cellar: :any, arm64_tahoe:       "e1b7338285fd3ae759cb3d9b96e0038cfdf5a37b208629adde4ebefd015fbb48"
    sha256 cellar: :any, arm64_sequoia:     "c04082ddae0f6fa43f3135d425cc54b871af06a91c0cb497c3c92c060d7d8105"
    sha256 cellar: :any, arm64_linux:       "c08ea9be79ad214feb2afd8cada1a68e5ca30d229e7e32cdd308a366b3d8dfdc"
    sha256 cellar: :any, x86_64_linux:      "1e31ed8825c401a0b9012f75f35eb0640da2e35b3b63569834c04e70cbec999b"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ffmpeg"

  uses_from_macos "llvm" => :build
  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  # starts a server to test with
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args(path: "apps/sdrmm")
  end

  service do
    run [opt_bin/"sdrmm"]
    keep_alive true
    log_path var/"log/sdrmm.log"
    error_log_path var/"log/sdrmm.log"
  end

  test do
    assert_match(/\[ok\s*\] Device backends/, shell_output("#{bin}/sdrmm --doctor"))

    port = free_port
    pid = spawn bin/"sdrmm", "--bind", "127.0.0.1:#{port}"
    begin
      url = "http://127.0.0.1:#{port}"
      status = shell_output("curl -fsS --retry 30 --retry-delay 1 --retry-all-errors #{url}/api/status")
      assert_equal version.to_s, JSON.parse(status)["version"]
      assert_match '<div id="root"', shell_output("curl -fsS #{url}/")
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
