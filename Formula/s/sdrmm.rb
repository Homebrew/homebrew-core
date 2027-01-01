class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.8/sdrmm-2.5.8-src.tar.gz"
  sha256 "0a07ef07f375592f1f413a373cf4a6f45637f221ec279ad25d5e11adfe05fb78"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "6705f73f058f88b8defc473dedca67eda0bca7ee292c16f73f7181da32e76fea"
    sha256 cellar: :any, arm64_golden_gate: "928f2c702b95e98657c3f291a7dc0b5e32b3e150465eab01644841901448c18b"
    sha256 cellar: :any, arm64_tahoe:       "4bc72135f0031170afe6b3fe10d53caefdef82071eef3094ba335f226c9302b2"
    sha256 cellar: :any, arm64_sequoia:     "5946a11fc6b965c86dbe6cdeb65149c27462679129bfec0edc46fff1abeb01d4"
    sha256 cellar: :any, arm64_linux:       "d45238ada2ebee52b117e8335173cee7f7a4ca6b27183e2f9351d3ca500842e3"
    sha256 cellar: :any, x86_64_linux:      "78e2242ef69b329477620bb0a72c7e11ff4e3594f39827ccfb1931e46bcdee02"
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
