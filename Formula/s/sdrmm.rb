class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.5/sdrmm-2.5.5-src.tar.gz"
  sha256 "cfa30c62a5808a54927a0f11ff81b8fb4cf73ed815b4bd928fccaaf581ada891"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "76d59ca19c379e076d6675217254f14f6d4372dd2466161a58585a449c4afcc0"
    sha256 cellar: :any, arm64_golden_gate: "db9cfea0057c8da732e7adabf8672c38c87281900cc919a3b7e5187b76ec584f"
    sha256 cellar: :any, arm64_tahoe:       "219bdbe0ad5759b9277a1c9d6b4d03ea7d559c06345dcdd675e39f9bb66c5f2e"
    sha256 cellar: :any, arm64_sequoia:     "4677282b5b03fb364c7dafbf9afdb876bb398f6702ce5e74fd2d9afbfd547663"
    sha256 cellar: :any, arm64_linux:       "81d4774f9c4d9d544a35bbf9e8790817e7de3a0bbd5c194a84c708656222819c"
    sha256 cellar: :any, x86_64_linux:      "b0abdda023299a5aeec2aaf19b2f44c98496854b94c5a6fb7d2c79682ab9667c"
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
