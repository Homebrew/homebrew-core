class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.4.2.tar.gz"
  sha256 "0d31e5a86e8adb6303a9defa16500067e3b45e1435addeb1d2854095b3b618ec"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "b74eee3c9c781e5c5cda3e427ccb1594b325093d377ad9d361977545e9ad218f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a11f2d85a7d73d9a1fd70bfd9de0de22f656abd8c1dd0c6748575b56bc56031d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a11f2d85a7d73d9a1fd70bfd9de0de22f656abd8c1dd0c6748575b56bc56031d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a11f2d85a7d73d9a1fd70bfd9de0de22f656abd8c1dd0c6748575b56bc56031d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2afeb58ae55b1125cc99788b4cc65cf06c087b626746a85b32a27ac2fcbea9a4"
    sha256 cellar: :any,                 x86_64_linux:      "b0ee6143d765e533696b0b69c45da02f6fece42db7e7ebfbc1f6cbafae94b7b1"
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
