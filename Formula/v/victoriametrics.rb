class Victoriametrics < Formula
  desc "Cost-effective and scalable monitoring solution and time series database"
  homepage "https://victoriametrics.com/"
  url "https://github.com/VictoriaMetrics/VictoriaMetrics/archive/refs/tags/v1.158.0.tar.gz"
  sha256 "92be3f8f08b3ac98345cfe3af4bec9e884a6155260c3f239479f3cd1097de0fe"
  license "Apache-2.0"

  # There are tags like `pmm-6401-v1.89.1` in the upstream repo. They don't
  # actually represent releases, despite referring to one in the tag name.
  # Make sure we only match the ones using the common format.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "da11664f7a2dcf6574710da15eb14a69588260b6b257a7f969bdc60307be8665"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0c336c68e539108e6c9282f72eb4fd373f770ae4e7a33873ef05315aa8ca446"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca0e7a90e314f49c4ea98614454797d414b990e87252a7f959c6e0e2dcb3c240"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3c31e0a8bf10906f9a3277681615fc4ef6d44d933f5d997e2eea9021226ceb69"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5abc90306da92fd955d297995c1816bfe5cdf052e3782232da446281602468f5"
    sha256 cellar: :any,                 x86_64_linux:      "240b9038bdd4a20975d6ac940589d884cee08cc00912a63c18bc80e8382d102f"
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
