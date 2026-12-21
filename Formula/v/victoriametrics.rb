class Victoriametrics < Formula
  desc "Cost-effective and scalable monitoring solution and time series database"
  homepage "https://victoriametrics.com/"
  url "https://github.com/VictoriaMetrics/VictoriaMetrics/archive/refs/tags/v1.159.0.tar.gz"
  sha256 "c9fd60722afde068b9131f594439f143dbac5a40e622c9ed7db7b1ea038635e7"
  license "Apache-2.0"

  # There are tags like `pmm-6401-v1.89.1` in the upstream repo. They don't
  # actually represent releases, despite referring to one in the tag name.
  # Make sure we only match the ones using the common format.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1fb8edf81be403ddd2a765a6829d00edf66ace0986df376b1780814a3c942f1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcf8e9b732e98704cdc7b1130418a9c7e198ed771701b99e2399128ba50b52b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc7a4d948f02d02481214dba94ed1fda2b2f82d0a959d971c4f4598dfe3dc660"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "355ad5240b5db1d5dd8bb6fc9ea8f7b4f07da5b58dec223d1e630820ac3fb501"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "574075beaedbad4d93b58772bf4518020634ebc1b9c57af782db57a6cd56eab7"
    sha256 cellar: :any,                 x86_64_linux:      "e5fd6445a96f9864549650352fcdc0bf6ee4faae4640dc8aa47339c43b09476b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/VictoriaMetrics/VictoriaMetrics/lib/buildinfo.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"victoria-metrics"), "./app/victoria-metrics"

    (etc/"victoriametrics/scrape.yml").write <<~YAML
      global:
        scrape_interval: 10s

      scrape_configs:
        - job_name: "victoriametrics"
          static_configs:
          - targets: ["127.0.0.1:8428"]
    YAML
  end

  service do
    run [
      opt_bin/"victoria-metrics",
      "-httpListenAddr=127.0.0.1:8428",
      "-promscrape.config=#{etc}/victoriametrics/scrape.yml",
      "-storageDataPath=#{var}/victoriametrics-data",
    ]
    keep_alive false
    log_path var/"log/victoria-metrics.log"
    error_log_path var/"log/victoria-metrics.err.log"
  end

  test do
    http_port = free_port

    (testpath/"scrape.yml").write <<~YAML
      global:
        scrape_interval: 10s

      scrape_configs:
        - job_name: "victoriametrics"
          static_configs:
          - targets: ["127.0.0.1:#{http_port}"]
    YAML

    with_test_process(bin/"victoria-metrics",
                      "-httpListenAddr=127.0.0.1:#{http_port}",
                      "-promscrape.config=#{testpath}/scrape.yml",
                      "-storageDataPath=#{testpath}/victoriametrics-data") do
      sleep 5
      assert_match "Single-node VictoriaMetrics", shell_output("curl -s 127.0.0.1:#{http_port}")

      assert_match version.to_s, shell_output("#{bin}/victoria-metrics --version")
    end
  end
end
