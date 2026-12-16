class Hysteria < Formula
  desc "Feature-packed proxy & relay tool optimized for lossy, unstable connections"
  homepage "https://hysteria.network/"
  url "https://github.com/apernet/hysteria/archive/refs/tags/app/v2.14.1.tar.gz"
  sha256 "c95abb8102b8830ea94ddb0f3c50479bfbb00bf167190b646dcfb08fd5f4f8e3"
  license "MIT"
  head "https://github.com/apernet/hysteria.git", branch: "master"

  bottle do
    manifest_sha256 "e639ebeca899d9960eef4ff69492aaef981cce5dff9ecac4385e068ef5dfaf9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ffd798be3fac2dd5d8f63f0bf0c92e3f673f23e537e91d02ef3c7bd15114a0e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eed5c961cb79937947de9f6be8b2781cdcdf2ffc57f7d3df61f00471912904a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a84267ec7aa00f926ecdf9dc357210da9969c93f1089811e1f1abb78b204bbe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0feb782a3800de3a44da1419a74d99daba9793c4f834f1e3f8dbc23e74178dc1"
    sha256 cellar: :any,                 x86_64_linux:      "f1640f54e28fdc228cb1a7af145261c6d2dc752b1a430c476b2501238e3e6c26"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    pkg = "github.com/apernet/hysteria/app/v2/cmd"
    ldflags = %W[
      -X #{pkg}.appVersion=v#{version}
      -X #{pkg}.appDate=#{time.iso8601}
      -X #{pkg}.appType=release
      -X #{pkg}.appCommit=#{tap.user}
      -X #{pkg}.appPlatform=#{OS.kernel_name.downcase}
      -X #{pkg}.appArch=#{Hardware::CPU.arch}
    ]
    system "go", "build", *std_go_args(ldflags:), "./app"

    generate_completions_from_executable(bin/"hysteria", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"hysteria", "--config", etc/"hysteria/config.yaml"]
    run_type :immediate
    keep_alive true
  end

  test do
    port = free_port
    (testpath/"config.yaml").write <<~YAML
      listen: :#{port}
      acme:
        domains:
          - your.domain.com
        email: your@email.com

      obfs:
        type: salamander
        salamander:
          password: cry_me_a_r1ver
    YAML
    output = shell_output("#{bin}/hysteria server --disable-update-check -c #{testpath}/config.yaml 2>&1", 1)
    assert_match "maintenance	started background certificate maintenance", output

    assert_match version.to_s, shell_output("#{bin}/hysteria version")
  end
end
