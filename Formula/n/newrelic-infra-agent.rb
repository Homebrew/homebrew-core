class NewrelicInfraAgent < Formula
  desc "New Relic infrastructure agent"
  homepage "https://github.com/newrelic/infrastructure-agent"
  url "https://github.com/newrelic/infrastructure-agent.git",
      tag:      "2.2.0",
      revision: "d5015aae5afbebd10fa0c0f8e2c031a4ecb51ad1"
  license "Apache-2.0"
  head "https://github.com/newrelic/infrastructure-agent.git", branch: "master"

  # Upstream sometimes creates a tag with a stable version format but marks it
  # as pre-release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0f6d1b612feae457ea833110a75f893634c48734b4eddfbcb0ce530a6dfd19ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e2d49c3c5bb995c6c01af70de78369af26180fac44948cd9ad4697095032a06"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e85e24445673e233e45d7ac25d97efc1909128dcc8cc3e2bb5a2725c44c19814"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "621d405eabe975a2e2faf347a25c8d377128297a4c7a7f7b230f1aef03c1c02a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "53832014b65e75acccdd5e81104d7e1f6ba2ba659bb5386d881ce6c677405433"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f78989ccf48dce85ac64d9a76ce569a8d0810d5cb32cb6200dbd9576b291fa13"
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
