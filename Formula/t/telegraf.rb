class Telegraf < Formula
  desc "Plugin-driven server agent for collecting & reporting metrics"
  homepage "https://www.influxdata.com/time-series-platform/telegraf/"
  url "https://github.com/influxdata/telegraf/archive/refs/tags/v1.41.0.tar.gz"
  sha256 "8146fbfcff3a00c7031fa6f2a6cc94288d719d86fe70c717d5c7c66f2a69c5f8"
  license "MIT"
  head "https://github.com/influxdata/telegraf.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9b78e49e161d776b985d74dada250ad2e88d2eea16cae6d1546fc124a22d80fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "141b787794509f3869419a0aec8ce2890e6c64ae9aad81c852a4eeb5c018786f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "509e50b9d094384b9c174f05e7c72cfdf1f4d649a1c315e19a787bec29bb7752"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ab5a9f17e64a1b07a7ad98020c2a457e5223f28de08d408fcd4b93962a2dd5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2e03213dfece3d81ed0314a037ef9f77e71e6ce412651e0051400e0503594d1"
    sha256 cellar: :any,                 x86_64_linux:      "49fbd31233020e5e1646a313d4734f5d3436f3b31e9302551d4ea9641d27a963"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    build_version = build.head? ? "0.0.0-#{version}" : version
    ldflags = "-X github.com/influxdata/telegraf/internal.Version=#{build_version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/telegraf"

    (buildpath/"telegraf.conf").write Utils.safe_popen_read(bin/"telegraf", "config")
    etc.install "telegraf.conf"
    # Create directory for additional user configurations
    (etc/"telegraf.d").mkpath
  end

  service do
    run [opt_bin/"telegraf", "-config", etc/"telegraf.conf", "-config-directory", etc/"telegraf.d"]
    keep_alive true
    working_dir var
    log_path var/"log/telegraf.log"
    error_log_path var/"log/telegraf.log"
    environment_variables HOME: HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/telegraf --version")
    (testpath/"config.toml").write shell_output("#{bin}/telegraf -sample-config")
    system bin/"telegraf", "-config", testpath/"config.toml", "-test", "-input-filter", "cpu:mem"
  end
end
