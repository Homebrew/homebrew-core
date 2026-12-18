class Tinyice < Formula
  desc "Modern, all-in-one Icecast-compatible audio/video streaming server"
  homepage "https://datanoisetv.github.io/tinyice/"
  url "https://github.com/DatanoiseTV/tinyice/archive/refs/tags/v2.14.0.tar.gz"
  sha256 "08fbac6f2018072137f63f765ce655aab9ab69b4fa2108f558ed5507c4f7b1cb"
  license "Apache-2.0"
  head "https://github.com/DatanoiseTV/tinyice.git", branch: "main"

  bottle do
    manifest_sha256 "77107f1858dc2c6cdb24912b1526fb65804cbcdd1cc9a383cbfc2a7df688b439"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f405d954012ea20f1077c721e24eac42a3cb631824a28b09979f2293ace703b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f405d954012ea20f1077c721e24eac42a3cb631824a28b09979f2293ace703b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f405d954012ea20f1077c721e24eac42a3cb631824a28b09979f2293ace703b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "86e3b358266761c8eaa33fd480cf810e58c0e05267104a98db986ea9e5e0545b"
    sha256 cellar: :any,                 x86_64_linux:      "8d25f47c9028b0fc7d44cac1b6d490c511df73b535f420382847a2b33559cc0e"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"tinyice"]
    keep_alive true
    working_dir var/"tinyice"
    log_path var/"log/tinyice.log"
    error_log_path var/"log/tinyice.log"
  end

  test do
    port = free_port

    # Write minimal config
    (testpath/"tinyice.json").write <<~JSON
      {
        "bind_host": "127.0.0.1",
        "port": "#{port}",
        "admin_user": "admin",
        "admin_password": "test"
      }
    JSON

    pid = spawn bin/"tinyice", chdir: testpath
    sleep 3

    begin
      output = shell_output("curl -s --fail http://127.0.0.1:#{port}/")
      assert_match("TinyIce", output)
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
