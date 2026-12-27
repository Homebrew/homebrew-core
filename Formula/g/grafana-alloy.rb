class GrafanaAlloy < Formula
  desc "OpenTelemetry Collector distribution with programmable pipelines"
  homepage "https://grafana.com/oss/alloy-opentelemetry-collector/"
  url "https://github.com/grafana/alloy/archive/refs/tags/v1.23.0.tar.gz"
  sha256 "773ce273ed27d8990e6f35e432859ab5d563b37cbc154fb3c532e3ed76bde3b1"
  license "Apache-2.0"
  head "https://github.com/grafana/alloy.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5dd0b85d493299952015338d7ecf756af196d4470094e78f4c1a6cbde8c56010"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f58ace34e9b892259b93067a6c0b9633bc1519154056148e8e512792c8d7cd65"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c804a5fc799b1884d61ec4d6e1a668e55373e542f42b6f034223e5e2a1f933e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99e2f91f41d8561c6b9b00440fe9a08405512bb3b077da26186f164633d9fd25"
    sha256 cellar: :any,                 arm64_linux:       "a24324eb48ae25d569b56c8c7407349eabe570878cfc314b1d2acdd38ebbf830"
    sha256 cellar: :any,                 x86_64_linux:      "e03531c472b8c299e753e138dfb60c342a0fe02160a749ac8030edb9e626b504"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  on_linux do
    depends_on "systemd" # for go-systemd (dlopen-ed)
  end

  conflicts_with "alloy-analyzer", because: "both install `alloy` binaries"

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "collector"
    cd "internal/web/ui" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required (for godror)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    ldflags = %W[
      -X github.com/grafana/alloy/internal/build.Branch=HEAD
      -X github.com/grafana/alloy/internal/build.Version=v#{version}
      -X github.com/grafana/alloy/internal/build.BuildUser=#{tap.user}
      -X github.com/grafana/alloy/internal/build.BuildDate=#{time.iso8601}
    ]

    # https://github.com/grafana/alloy/blob/main/tools/make/packaging.mk
    tags = %w[netgo embedalloyui]
    tags << "promtail_journal_enabled" if OS.linux?

    cd "internal/web/ui" do
      system "npm", "--offline", "run", "build"
    end

    system "go", "build", "-C", "collector", *std_go_args(ldflags:, tags:, output: bin/"alloy")

    generate_completions_from_executable(bin/"alloy", "completion")
    pkgetc.mkpath
  end

  def caveats
    "Alloy configuration directory is #{pkgetc}"
  end

  service do
    run [opt_bin/"alloy", "run", "--storage.path=#{var}/lib/grafana-alloy/data", etc/"grafana-alloy"]
    keep_alive true
    log_path var/"log/grafana-alloy.log"
    error_log_path var/"log/grafana-alloy.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/alloy --version")

    port = free_port
    with_test_process(bin/"alloy", "run", "--server.http.listen-addr=127.0.0.1:#{port}", testpath) do
      sleep 10
      output = shell_output("curl -s 127.0.0.1:#{port}/metrics")
      assert_match "alloy_build_info", output
    end
  end
end
