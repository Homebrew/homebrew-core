class Prometheus < Formula
  desc "Service monitoring system and time series database"
  homepage "https://prometheus.io/"
  url "https://github.com/prometheus/prometheus/archive/refs/tags/v3.17.0.tar.gz"
  sha256 "a55fa2e4434299eea144768fa77a6eef0d3bda52db35927e5b2d48d9bf2383d1"
  license "Apache-2.0"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "191c29f036dbe778a9f5980b121dd277933e9e70bdd3808880135e2859ba7011"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8777b5fd03afafc1d7b3acb2d34b01dbae4e91be8197c35f669ea706b04614e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e6176204d7625af7713005f236d2cb9147c159b2ee3946caef80daa309febc4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0e2f2e6f0b884a647a708a3f42db5767e53432455f9642cb0cd5d4ff5346ade"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "50075fafba02e381f0d78870c908261ff28ce4451a92f44c101cb801c8a7e9ce"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "55170e1a837ef8d5ee082e1f49f161e56ee8365fd465e2d5b6cab8f56005d7ac"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  resource "promu" do
    url "https://github.com/prometheus/promu/archive/refs/tags/v0.20.0.tar.gz"
    sha256 "2d2cfa1dbd56234580883c6bfc38b512a8795d67d3c5f2a15bf55c459dd9f21e"

    livecheck do
      url "https://raw.githubusercontent.com/prometheus/prometheus/refs/tags/v#{LATEST_VERSION}/Makefile.common"
      regex(/PROMU_VERSION[ \t]*[?+:!]?=[ \t]*v?(\d+(?:\.\d+)+)/i)
    end
  end

  deny_network_access!

  def fetch
    ENV["pnpm_config_pm_on_fail"] = "ignore"
    ENV["CI"] ||= "1" # make sure non-CI builds use --frozen-lockfile

    resource("promu").stage do
      system "go", "mod", "download"
    end
    system "go", "mod", "download"
    system "make", "ui-install"
  end

  def install
    resource("promu").stage do
      system "go", "build", *std_go_args(output: buildpath/"promu")
    end

    ENV.deparallelize
    ENV["pnpm_config_pm_on_fail"] = "ignore"

    system "make", "ui-build"
    system "make", "build", "PROMU=#{buildpath}/promu"
    bin.install %w[promtool prometheus]

    (bin/"prometheus_brew_services").write <<~BASH
      #!/bin/bash
      exec #{bin}/prometheus $(<#{etc}/prometheus.args)
    BASH

    (buildpath/"prometheus.args").write <<~EOS
      --config.file #{etc}/prometheus.yml
      --web.listen-address=127.0.0.1:9090
      --storage.tsdb.path #{var}/prometheus
    EOS

    (buildpath/"prometheus.yml").write <<~YAML
      global:
        scrape_interval: 15s

      scrape_configs:
        - job_name: "prometheus"
          static_configs:
          - targets: ["localhost:9090"]
    YAML
    etc.install "prometheus.args", "prometheus.yml"
  end

  def caveats
    <<~EOS
      When run from `brew services`, `prometheus` is run from
      `prometheus_brew_services` and uses the flags in:
         #{etc}/prometheus.args
    EOS
  end

  service do
    run [opt_bin/"prometheus_brew_services"]
    keep_alive false
    log_path var/"log/prometheus.log"
    error_log_path var/"log/prometheus.err.log"
  end

  test do
    (testpath/"rules.example").write <<~YAML
      groups:
      - name: http
        rules:
        - record: job:http_inprogress_requests:sum
          expr: sum(http_inprogress_requests) by (job)
    YAML

    system bin/"promtool", "check", "rules", testpath/"rules.example"
  end
end
