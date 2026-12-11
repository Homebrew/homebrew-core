class NewrelicInfraAgent < Formula
  desc "New Relic infrastructure agent"
  homepage "https://github.com/newrelic/infrastructure-agent"
  url "https://github.com/newrelic/infrastructure-agent.git",
      tag:      "2.2.2",
      revision: "43ede73df33e8776c3cd58a42acc2aa72af6435b"
  license "Apache-2.0"
  head "https://github.com/newrelic/infrastructure-agent.git", branch: "master"

  # Upstream sometimes creates a tag with a stable version format but marks it
  # as pre-release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0e7114b529f903f87d64a852a80579fb5cc776c08341ebef8570428ef4fc664f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a20d4adab747cfe40a135cbaf64b45cb89ac2f558b39c3505ebbb9036ffc72b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "47195edda85ee53eba85098a91d97e3e08a049f0deebd2e9961b5db3b3596af3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ecb33972f9341da0bcde64338f7542078a818d8a50330f5b97ec3ae1fa0e8290"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fff6738f06099eb76e57d45077f66df87a2a52a495b346036e1a4fd8cede4f3d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "249ded24da8c97a4c2d72971be88588beb0234d59bae2aadc1eab62672fa3315"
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
