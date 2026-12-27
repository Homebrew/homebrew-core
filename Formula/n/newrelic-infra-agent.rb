class NewrelicInfraAgent < Formula
  desc "New Relic infrastructure agent"
  homepage "https://github.com/newrelic/infrastructure-agent"
  url "https://github.com/newrelic/infrastructure-agent.git",
      tag:      "2.3.0",
      revision: "8dd62ef65b155eabc2ac7d73a7442ef5731ee732"
  license "Apache-2.0"
  head "https://github.com/newrelic/infrastructure-agent.git", branch: "master"

  # Upstream sometimes creates a tag with a stable version format but marks it
  # as pre-release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b933cc4cf9f538ec6479a9ad6ee384b14e343563e3cc27a0ce826065c74733cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7326ad56e71906696b5270a4f9bacbcd814b998ca2454b77504877e43e3f0865"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f296dbe7248a89a5d43c71f129bd26f83388990cd4a3cf19c7e2987764a5203f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6119bb46548a51f37f3e8e037e7924d3e57d1845216c44f6b2d0b3a5446e10c4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd407171bd83e4df65461371cbdc9bc4a51b5f87be1c13ee20e3d99e6dc71d0a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7bc0c0fd6189d2babec4d18aa435aa0b72ca2440b7579c41f919edd4ea2ed65f"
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
