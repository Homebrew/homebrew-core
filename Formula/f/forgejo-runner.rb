class ForgejoRunner < Formula
  desc "Official Actions runner for Forgejo instances"
  homepage "https://code.forgejo.org/forgejo/runner"
  url "https://code.forgejo.org/forgejo/runner/archive/v13.3.0.tar.gz"
  sha256 "d3ffdb586c8ea16cf2c18e68cdee9cf66dbc31a2a08e651987ab64df17b48170"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://code.forgejo.org/api/v1/repos/forgejo/runner/releases/latest"
    strategy :json do |json|
      json["tag_name"]&.delete("v")
    end
  end

  bottle do
    manifest_sha256 "807dca10011d2caef5a3f7ca4b009b620612edbe0f0f716d469ae7c25d1909c8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1441e9c38cbc1218324ca35bcb89302cf05ced203898c86cb2453ea78bf6032"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1441e9c38cbc1218324ca35bcb89302cf05ced203898c86cb2453ea78bf6032"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1441e9c38cbc1218324ca35bcb89302cf05ced203898c86cb2453ea78bf6032"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e77f5eab395c049935ea94d1928772eaa8c792581262ea375f347a94689217bc"
    sha256 cellar: :any,                 x86_64_linux:      "9f132a5e075b9e2133db544a13eb7dc74f58af6ac73232fdd36127525f8a5598"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X code.forgejo.org/forgejo/runner/v#{version.major}/internal/pkg/ver.version=v#{version}]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"forgejo-runner", shell_parameter_format: :cobra)

    (buildpath/"config.yaml").write Utils.safe_popen_read(bin/"forgejo-runner", "generate-config")
    pkgetc.install "config.yaml"
  end

  def caveats
    "Config file: #{pkgetc}/config.yaml"
  end

  service do
    run [opt_bin/"forgejo-runner", "daemon", "--config", etc/"forgejo-runner/config.yaml"]
    keep_alive successful_exit: true
    environment_variables PATH: std_service_path_env

    working_dir var/"lib/forgejo-runner"
    log_path var/"log/forgejo-runner.log"
    error_log_path var/"log/forgejo-runner.err"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/forgejo-runner --version")
    output = shell_output("#{bin}/forgejo-runner generate-config")
    assert_match "container:", output
  end
end
