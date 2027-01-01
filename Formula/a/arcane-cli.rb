class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "199f5a2019e03c16a6becc4439e9b005e53671902c8c28c9666135a035d8362d"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "319ded5b988d87976ba2a7c86e6bef160fa3c17e7466bc9270359c9222b80197"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0135d5dd6de966ca3d4c428fb334ceb85475ffad6cd93c380d4fc231dcf6ebc1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0135d5dd6de966ca3d4c428fb334ceb85475ffad6cd93c380d4fc231dcf6ebc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0135d5dd6de966ca3d4c428fb334ceb85475ffad6cd93c380d4fc231dcf6ebc1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "42a499ce528ef25b3ae9528ff3c021f8618e2532bf51a1ce556a4eb72be76423"
    sha256 cellar: :any,                 x86_64_linux:      "82fb4b8dd039a7b5428c2ba9fe07d93c820356371fbc353ebdb80c68682da31c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # The top-level go.work also pulls in the backend's dependencies
    ENV["GOWORK"] = "off"
    system "go", "mod", "download", "-C", "cli"
  end

  def install
    ENV["GOWORK"] = "off"

    # Homebrew manages upgrades, so drop the self-update command
    inreplace "cli/pkg/root.go" do |s|
      s.gsub! "\t\"getarcane.dev/cli/v3/pkg/selfupdate\"\n", ""
      s.gsub! "selfupdate.Command(), ", ""
    end

    cd "cli" do
      ldflags = %W[
        -X getarcane.dev/cli/v3/internal/config.Version=#{version}
        -X getarcane.dev/cli/v3/internal/config.Revision=#{tap.user}
      ]
      system "go", "build", *std_go_args(ldflags:)
    end
    generate_completions_from_executable(bin/"arcane-cli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/arcane-cli --version")

    config = testpath/"arcanecli.yml"
    system bin/"arcane-cli", "--config", config, "config", "init"
    system bin/"arcane-cli", "--config", config, "config", "set", "server-url", "http://127.0.0.1:3552"
    assert_match "server_url: http://127.0.0.1:3552", config.read

    output = shell_output("#{bin}/arcane-cli --config #{config} version 2>&1")
    assert_match "authentication is not configured", output

    assert_match(/^ARCANE_ENCRYPTION_KEY=\h{64}$/, shell_output("#{bin}/arcane-cli generate secret --format hex"))
  end
end
