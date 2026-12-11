class Victorialogs < Formula
  desc "Open source user-friendly database for logs from VictoriaMetrics"
  homepage "https://docs.victoriametrics.com/victorialogs/"
  url "https://github.com/VictoriaMetrics/VictoriaLogs/archive/refs/tags/v1.56.0.tar.gz"
  sha256 "df394b204555e5d805209f9db9695c999bdaaf69cd5a60e5f5c9a94a75d660d9"
  license "Apache-2.0"

  # The Git tags are interspersed with higher versions like 1.118.0, so we check
  # the "latest" release instead of the Git tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b0d65e5beee40c28caea01a6b35cd754b4dbc01f8e13cd57b0ba68befd839c6b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a32ac32871c3e054172712cf6f12cbdb6ad81fe48189d108869e22fd14344ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "20ff84cf1684ff422dc53533ed85371e78ad7c3a274de87d7712802fd42d2914"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa476f0b95cc3fbb40c937f641464d4ec5d81be3080fdf6bb1152664bb5e0442"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2559f5078e1f2b5cf7ee014bfeb4f02fc1ab299cb935e0f3de629bb46d2e8338"
    sha256 cellar: :any,                 x86_64_linux:      "73c80c484dfe481069f33550c8ae5e4b77b5c093ece47677f68835d9a93d1f21"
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
