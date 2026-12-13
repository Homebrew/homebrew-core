class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.3/sdrmm-2.5.3-src.tar.gz"
  sha256 "ea263101accda0d5fddb24a368246f69ba4b9cb436596c279ba4101c58ce2db7"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "a3b2613fe59fde7d98b79169323aa78ee5c24021c24606986730300944af1a90"
    sha256 cellar: :any, arm64_golden_gate: "f0dcb0507bc72e7d1bf11ea79c8bef85c3558c4be469d502a2a6cc31cecf1d1e"
    sha256 cellar: :any, arm64_tahoe:       "98a355ab01b24dc1c2f6534e64dda20134fb18dfb6abdebcb739dbaf953b079e"
    sha256 cellar: :any, arm64_sequoia:     "248125d5cef5b478786e0a3f00f8bad0f499fb79a26be10a6502ced976e6252c"
    sha256 cellar: :any, arm64_linux:       "d1fc360cf275d442ccdabaa351590f4a12812dc324c9614648174d3e2ef1cc67"
    sha256 cellar: :any, x86_64_linux:      "8258025c9429d5d93053b79a59d13f09ce511e51339775cfca92fbdb793d7c6e"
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
