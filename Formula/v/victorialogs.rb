class Victorialogs < Formula
  desc "Open source user-friendly database for logs from VictoriaMetrics"
  homepage "https://docs.victoriametrics.com/victorialogs/"
  url "https://github.com/VictoriaMetrics/VictoriaLogs/archive/refs/tags/v1.57.0.tar.gz"
  sha256 "fed90a0eb0fb743c4e77c377f32e33f9e8aabaa62a1aa50bb77b4797c70d97bb"
  license "Apache-2.0"

  # The Git tags are interspersed with higher versions like 1.118.0, so we check
  # the "latest" release instead of the Git tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "23667444de9da0527c7cd520003ed282122c301ba27509e0770c4dd0e266a0de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb7739d0ccf23fa5e3e694f142bf59032b84b2ea590c9feb87f3ba4a5a57b428"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41944a322733acf718d6d053da62e4c24b190934a64ceb8c753d5178b4dd98b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56fb6b717a8e22d6a3f3d38e2a16ffb36e5747e683a94b54713e1c7e928e0469"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f60b64cc18f84197c9731c4cc938a002a5525a5d109200b8df79d0c2adace8bc"
    sha256 cellar: :any,                 x86_64_linux:      "8551c1acd2e498dd3a42b94815e2bce4051894deaf673dc371dbeff7e9c0590a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/VictoriaMetrics/VictoriaMetrics/lib/buildinfo.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"victoria-logs"), "./app/victoria-logs"
  end

  service do
    run [
      opt_bin/"victoria-logs",
      "-httpListenAddr=127.0.0.1:9428",
      "-storageDataPath=#{var}/victorialogs-data",
    ]
    keep_alive false
    log_path var/"log/victoria-logs.log"
    error_log_path var/"log/victoria-logs.err.log"
  end

  test do
    http_port = free_port

    with_test_process(bin/"victoria-logs",
                      "-httpListenAddr=127.0.0.1:#{http_port}",
                      "-storageDataPath=#{testpath}/victorialogs-data") do
      sleep 5
      assert_match "VictoriaLogs", shell_output("curl -s 127.0.0.1:#{http_port}")

      assert_match version.to_s, shell_output("#{bin}/victoria-logs --version")
    end
  end
end
