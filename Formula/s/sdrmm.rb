class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.6/sdrmm-2.5.6-src.tar.gz"
  sha256 "7929ee7ee47f6419ed0016c520d78399c0784504a753963d79dbe9a54fc94ea0"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "2e6483a3936c177997c6c381f7ed275f9dd815530a57695647aa59d7e7db7b8a"
    sha256 cellar: :any, arm64_golden_gate: "43c6e6af24946d595485aee876aa6bf81740d4aba637401cc2dd59d94e885e6b"
    sha256 cellar: :any, arm64_tahoe:       "f5621dd98981ce8413735795644da2065691e76806cae00317a87663c31fbdcb"
    sha256 cellar: :any, arm64_sequoia:     "634fe2ccf72b208e3fa8745c2148195335c98d97b88278d0f05218c53004560b"
    sha256 cellar: :any, arm64_linux:       "87a1109c52fd4f8366315a38f5e15b3f46143b691ce7877f711014343e58df29"
    sha256 cellar: :any, x86_64_linux:      "97730b51c38e1b07a58feaf342750caed5b7ae32e02e2c4c8e2a9e6d8e081fc0"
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
