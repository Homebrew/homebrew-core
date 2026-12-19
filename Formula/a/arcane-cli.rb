class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.4.1.tar.gz"
  sha256 "d843abf5c00f02221c6f08fc77e97280a2f9043e7a29811f7e305cb7854e6aab"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "df661fb41aa932ab96b7a40a0f14c6a966fbb676e0193da8c6a5fce1e7d12879"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "527df3c0d9870cbd817f8423faa0b2425f018b6b3bfb9dd178c7d67b78279393"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "527df3c0d9870cbd817f8423faa0b2425f018b6b3bfb9dd178c7d67b78279393"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "527df3c0d9870cbd817f8423faa0b2425f018b6b3bfb9dd178c7d67b78279393"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad736a4b4ac245ae42a3096efd4371eb0a1a1aa754e7172d8e51e3fad6cd90cf"
    sha256 cellar: :any,                 x86_64_linux:      "4782f6b9b8955939656bfb2a5985971be32b0e37be5c8121634a3a2a2ed94ced"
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
