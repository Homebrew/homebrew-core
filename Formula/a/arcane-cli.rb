class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.3.1.tar.gz"
  sha256 "a5e8fef54fdaeb0914095954cf44f9237afd2baa69d09a2744dd89262eb76c94"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "0c16744a962cf7df3b4a57d9fa039d3037a3ad4d5b6c940a13ffe0861d3f0811"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43a684754b66ec0255d5e3f376802693c1744bfac9caa3a13aac020d90c8eeff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43a684754b66ec0255d5e3f376802693c1744bfac9caa3a13aac020d90c8eeff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "43a684754b66ec0255d5e3f376802693c1744bfac9caa3a13aac020d90c8eeff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3296749c7955d475dee537d2de284314f5ec5b0a3359a47d337a4485fb682f43"
    sha256 cellar: :any,                 x86_64_linux:      "7bb13a4cf870e8841c18518c9730a295987fe0f63bee5501c8097bab28753f53"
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
