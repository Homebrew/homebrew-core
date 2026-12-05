class GiteaRunner < Formula
  desc "Official Actions runner for Gitea"
  homepage "https://gitea.com/gitea/runner"
  url "https://gitea.com/gitea/runner/archive/v6.2.0.tar.gz"
  sha256 "50376d8028984331ad18f56fb07ce50d9ec6a302774683a784467375d5aa2a3b"
  license "MIT"

  bottle do
    manifest_sha256 "426fca9cf64dd6ff62ca9abf86448cae6154c42fb9dc0e074f14c6cf37590300"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e4b06dbadbf00158ddfff504fa33a03ac23ef0fcf2b11dfce461bd90b6f87e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "549e09a9be7fd890fed5b798debadcf9360c899ec28e594201fcacb376e24647"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d833c1b507345571872742952d6383ec4b19d4b18aa4601a3122b2114ab90e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f29ee79b6e8c1d75b1d535677205d78d0ec244be4a63fd5412e5361972b8ef6e"
    sha256 cellar: :any,                 x86_64_linux:      "41113117ea1ab889a81e14cafa5c8a7a9b9a91e34cea59e6cedafff15bd5c872"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X gitea.com/gitea/runner/internal/pkg/ver.version=v#{version}]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"gitea-runner", shell_parameter_format: :cobra)

    (buildpath/"config.yaml").write Utils.safe_popen_read(bin/"gitea-runner", "generate-config")
    pkgetc.install "config.yaml"
    # Create working dir for services
  end

  def caveats
    "Config file: #{pkgetc}/config.yaml"
  end

  service do
    run [opt_bin/"gitea-runner", "daemon", "--config", etc/"gitea-runner/config.yaml"]
    keep_alive successful_exit: true
    environment_variables PATH: std_service_path_env

    working_dir var/"lib/gitea-runner"
    log_path var/"log/gitea-runner.log"
    error_log_path var/"log/gitea-runner.err"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gitea-runner --version")
    args = %w[
      --no-interactive
      --instance https://gitea.com
      --token INVALID_TOKEN
    ]
    output = shell_output("#{bin}/gitea-runner register #{args.join(" ")} 2>&1", 1)
    assert_match "Error: failed to register runner", output
  end
end
