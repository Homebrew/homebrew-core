class ArcaneCli < Formula
  desc "Command-line client for the Arcane Docker management platform"
  homepage "https://getarcane.app"
  url "https://github.com/getarcaneapp/arcane/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "5694ff895083096e582125522ce1d55a20a94c802e8abe6d669952d20a807730"
  license "BSD-3-Clause"
  head "https://github.com/getarcaneapp/arcane.git", branch: "main"

  bottle do
    manifest_sha256 "9064adc5cefbfdfb040a246e1efb20bf3f9ea2669c5bcf8ccf9f0365ce11397c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "226f44a8fa254ddd1e128455046bdd56adfa2edd219c691c44a6f6e75c6d7eb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "226f44a8fa254ddd1e128455046bdd56adfa2edd219c691c44a6f6e75c6d7eb4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "226f44a8fa254ddd1e128455046bdd56adfa2edd219c691c44a6f6e75c6d7eb4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5560f94b266be1ee932fd954879f9afa2dc2a212beee79aa822fce0c5ee33d83"
    sha256 cellar: :any,                 x86_64_linux:      "ff68643aca562028de504c502be9e4ea42e0ce7c17deb432836b6fbc79822ff3"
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
