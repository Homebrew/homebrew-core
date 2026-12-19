class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.4.1.tar.gz"
  sha256 "d843abf5c00f02221c6f08fc77e97280a2f9043e7a29811f7e305cb7854e6aab"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "75c35af4d39d055ac67c52dbd1cd7c013bbd15bf10c76aa00dbfe788d87bbe41"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7da565d4d8482fa7e6eed0897b9dd83f95e4715a7bb22a0965ae2bed9315e284"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7da565d4d8482fa7e6eed0897b9dd83f95e4715a7bb22a0965ae2bed9315e284"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7da565d4d8482fa7e6eed0897b9dd83f95e4715a7bb22a0965ae2bed9315e284"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "94a7c0c2f873b0065e7288a874f8d3828b25cf489c7109352359fde4e18debb8"
    sha256 cellar: :any,                 x86_64_linux:      "5050e37c775b88a694c6f363516461a32f4ca3a1b7c5ff1e4324039c0b73ed4f"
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
