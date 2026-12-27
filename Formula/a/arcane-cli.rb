class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "49a634008e1ab953370eb78bceaaed3bf79c25f79718a750100b4749df03f2a2"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "f6f514883ffd362291af23da92836720f9c6b194954d382a4360574dc946e9ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ee245ea64a10cfc5ab78623c50574a88603e9cd027031dbdc40d117c37241ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ee245ea64a10cfc5ab78623c50574a88603e9cd027031dbdc40d117c37241ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ee245ea64a10cfc5ab78623c50574a88603e9cd027031dbdc40d117c37241ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ccfd70b810ea0b21d2b3a61b14409b87b6161b39994a74fb3b4bb5bc4132ae9"
    sha256 cellar: :any,                 x86_64_linux:      "79c05da303efb1436c3c37f84285f21437b4663895901305cd73ff4c1e060ca9"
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
