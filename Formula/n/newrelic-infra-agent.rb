class NewrelicInfraAgent < Formula
  desc "New Relic infrastructure agent"
  homepage "https://github.com/newrelic/infrastructure-agent"
  url "https://github.com/newrelic/infrastructure-agent.git",
      tag:      "2.2.1",
      revision: "588ca9e4264c21321f266a2473bd3938540c2aa7"
  license "Apache-2.0"
  head "https://github.com/newrelic/infrastructure-agent.git", branch: "master"

  # Upstream sometimes creates a tag with a stable version format but marks it
  # as pre-release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7223c4e94ab4432db5fcd4bf2ff5fca541c0d9f2830a689b1c4b006da3775016"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "01b67c49e6dea91f1ec6e91451afb7aacc111e47ffdc8538ee6782f3fb7776a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8b34c4366803c93f236574f6e4efbba526ddf9bd719f2c8c7cdf7bf1eae4297"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23b2894d7d9b455fd1bdb9bcf6ce310479fc109ac0c7a16692284f4a440bd956"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c9ab0888bcc8aaa6d24003f0de75235679d25e4c116b116bf7055c7625d24324"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e94cc63de90d165a88b26c699191fd1d963226542b116a0af7044530e22a6049"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    goarch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    os = OS.kernel_name.downcase
    ENV["VERSION"] = version.to_s
    ENV["GOOS"] = os
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ENV["GOARCH"] = goarch

    system "make", "dist-for-os"
    bin.install "dist/#{os}-newrelic-infra_#{os}_#{goarch}/newrelic-infra"
    bin.install "dist/#{os}-newrelic-infra-ctl_#{os}_#{goarch}/newrelic-infra-ctl"
    bin.install "dist/#{os}-newrelic-infra-service_#{os}_#{goarch}/newrelic-infra-service"
    (var/"db/newrelic-infra").install "assets/licence/LICENSE.macos.txt" if OS.mac?
    (etc/"newrelic-infra").mkpath
  end

  service do
    run [opt_bin/"newrelic-infra-service", "-config", etc/"newrelic-infra/newrelic-infra.yml"]
    log_path var/"log/newrelic-infra/newrelic-infra.log"
    error_log_path var/"log/newrelic-infra/newrelic-infra.stderr.log"
  end

  test do
    output = shell_output("#{bin}/newrelic-infra -validate")
    assert_match "config validation", output
  end
end
