class GiteaRunner < Formula
  desc "Official Actions runner for Gitea"
  homepage "https://gitea.com/gitea/runner"
  url "https://gitea.com/gitea/runner/archive/v6.2.1.tar.gz"
  sha256 "3a4f6beb165db518988359303c4f25a317f7321d6d8e2e63e89d9c88b616bdc6"
  license "MIT"

  bottle do
    manifest_sha256 "ababd52f1d0da221566bbd5135125b69512da4a12aadd5765beb72e9c2b3732d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a03f2161510de2fe0eb265957e7784a3945fff7488c9d7dc8eaf084b379d8b0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86614c0ce808b74adc2e902eaca3b21b58522202bd00a466bbce925db947c482"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df20beafab76695a4fe57c0d5c4ab8da9314ccc14705a7448934fb15b80e139a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "88084d6dc068ddb16db25afdf03320c8ee2370a5b3eae26bffbff50cf569352e"
    sha256 cellar: :any,                 x86_64_linux:      "2c14e07f132105664c6099b595eb641db8f39157d1108563596673d1a6f0253f"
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
