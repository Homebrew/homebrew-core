class Sdrmm < Formula
  desc "Modular, client-server software-defined radio"
  homepage "https://github.com/Newspicel/sdrminusminus"
  url "https://github.com/Newspicel/sdrminusminus/releases/download/v2.5.7/sdrmm-2.5.7-src.tar.gz"
  sha256 "2bc4ccbfc2cb7d446affa6aa948447325b85a47617d4f833c6abf38e4322b010"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "68ae248bb7569868c879845c7a8d54d3b16016642090e56307e6fd1c74624017"
    sha256 cellar: :any, arm64_golden_gate: "cdfa8313ac8df8fe0b3d44221a4ad4bb25d6a9354ed9807a7738db93b8122d54"
    sha256 cellar: :any, arm64_tahoe:       "53f1ae4a0b597cf6da38cc748c4ba299edd4f1d67183ac70a857efd35d15eb8e"
    sha256 cellar: :any, arm64_sequoia:     "add2d2a1d926b4dfb04b5f37485e7912b23d4085b148e5e35e5a803074f96b41"
    sha256 cellar: :any, arm64_linux:       "a43e46b49ae4f5b955c15a34a5d7cf9a9432cb1ba7ffd19972fd08c340890b5d"
    sha256 cellar: :any, x86_64_linux:      "847f66476732e524eafbab69007d2eb77e9c2d9a5f7098569c0d81f606597229"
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
