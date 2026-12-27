class Mihomo < Formula
  desc "Another rule-based tunnel in Go, formerly known as ClashMeta"
  homepage "https://wiki.metacubex.one"
  url "https://github.com/MetaCubeX/mihomo/archive/refs/tags/v1.19.36.tar.gz"
  sha256 "5aa7833cb1aa17b39131f6423da2c87180d7a7e18a556634b3339b809b00122a"
  license "GPL-3.0-or-later"
  head "https://github.com/MetaCubeX/mihomo.git", branch: "main"

  bottle do
    manifest_sha256 "cf3b5fdf6210cc848b6384c803f1ca56decc37c8314e88081ae36710e54da69d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f50b19cb24dca0cd8de36679417f74176f5cc075a29aaf9b6edc83382d509b96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b51f255eacb364eb3a8c914d3f20fc1a92417ba96722c94dcfc44c561e559049"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cf97363e8e55bb497b8fcb1ce592cc4653df349b6ec6a9ba4a4cc414bb18c6e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3d7c38707812ea55fabd0d79d9707a5767430fccf1e4d954d2b5683feb69b5ea"
    sha256 cellar: :any,                 x86_64_linux:      "c78b8ea683ab0d74d98b8693695a5e955722a61fb95f1d6eb4178a7e8105bd6f"
  end

  depends_on "go" => :build

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -buildid=
      -X "github.com/metacubex/mihomo/constant.Version=#{version}"
      -X "github.com/metacubex/mihomo/constant.BuildTime=#{time.iso8601}"
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "with_gvisor")

    (buildpath/"config.yaml").write <<~YAML
      # Document: https://wiki.metacubex.one/config/
      mixed-port: 7890
    YAML
    pkgetc.install "config.yaml"
  end

  def caveats
    <<~EOS
      You need to customize #{etc}/mihomo/config.yaml.
    EOS
  end

  service do
    run [opt_bin/"mihomo", "-d", etc/"mihomo"]
    keep_alive true
    working_dir etc/"mihomo"
    log_path var/"log/mihomo.log"
    error_log_path var/"log/mihomo.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mihomo -v")

    (testpath/"mihomo/config.yaml").write <<~YAML
      mixed-port: #{free_port}
    YAML
    system bin/"mihomo", "-t", "-d", testpath/"mihomo"
  end
end
