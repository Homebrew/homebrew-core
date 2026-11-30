class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.2.1.tar.gz"
  sha256 "12130e397a71512ab2ce5b1bd356106c621e00b755ddd5affadb9eb6f1398c41"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "253df96e6b08cf0fc16517d7e049995c1937ca5bce6a0b75d9d840c3a3de2790"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef4544f6b9703e73042e9cc249ba58de7cded7c0f0b4f71d0d467119ad7b7f5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef4544f6b9703e73042e9cc249ba58de7cded7c0f0b4f71d0d467119ad7b7f5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef4544f6b9703e73042e9cc249ba58de7cded7c0f0b4f71d0d467119ad7b7f5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b60b2e3b42a7b8eb5d9bd0a764786ee8606ab1417597fa7033f0b4c071eabef"
    sha256 cellar: :any,                 x86_64_linux:      "e0c92a1bb87c3d9679b1b29fe87771ed2d9dbe50231fac8bf66eaa82c646290f"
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
