class NewrelicInfraAgent < Formula
  desc "New Relic infrastructure agent"
  homepage "https://github.com/newrelic/infrastructure-agent"
  url "https://github.com/newrelic/infrastructure-agent.git",
      tag:      "2.3.1",
      revision: "5261c261842299d1ea547b62082579a0830d39cf"
  license "Apache-2.0"
  head "https://github.com/newrelic/infrastructure-agent.git", branch: "master"

  # Upstream sometimes creates a tag with a stable version format but marks it
  # as pre-release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fc8d26a1a196faf23d583ddb87a8b53baa52407af7099506653a3ca48dabf638"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "023da8680611cab3f9c69d3ecadc61ec59f15c557fc84ab107a264fb66e6a37d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59865003e1c88cf47b2a424ab15a2c1f8756d5f33ac25c8d2920a9d3193ee101"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "659075cc1cb155f0e9cdf3f67e0bf9462494bd2e36376c63c93cf3c13843ec4f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1eb0930d8e39f2aca5ec512d893bca250e6e5125d8b69d7b96f4527df12b8030"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dd5a54ffc3d57488de1bc331e87f389dfb63658692a8749c2c77bd6786b8edad"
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
