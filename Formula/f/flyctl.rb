class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.23",
      revision: "2f4e35032e2190cf418944b6fcf4d26c70dacbad"
  license "Apache-2.0"
  head "https://github.com/superfly/flyctl.git", branch: "master"

  # Upstream tags versions like `v0.1.92` and `v2023.9.8` but, as of writing,
  # they only create releases for the former and those are the versions we use
  # in this formula. We could omit the date-based versions using a regex but
  # this uses the `GithubLatest` strategy, as the upstream repository also
  # contains over a thousand tags (and growing).
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "04e4234c10a19334eb33e3de55e6a8f2600bf8ec374efb9a53b8ca85f3fef1ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "419072cde04b357b1693450aa416d735fce2aac46cdcac10d33ebf176af6df64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "419072cde04b357b1693450aa416d735fce2aac46cdcac10d33ebf176af6df64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "419072cde04b357b1693450aa416d735fce2aac46cdcac10d33ebf176af6df64"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ec9b50e816eca1da2c4f33c3aac088353dec3e19c7f9a3c8454a1a35c12bd9a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c4cfc5e7cf437d65ecf2468aeacd0a098f70370c782ca13462ee4c17e0a43e94"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/superfly/flyctl/internal/buildinfo.buildDate=#{time.iso8601}
      -X github.com/superfly/flyctl/internal/buildinfo.buildVersion=#{version}
      -X github.com/superfly/flyctl/internal/buildinfo.commit=#{Utils.git_short_head}
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "production")

    bin.install_symlink "flyctl" => "fly"

    %w[flyctl fly].each do |cmd|
      generate_completions_from_executable(bin/cmd, shell_parameter_format: :cobra)
    end
  end

  test do
    assert_match "flyctl v#{version}", shell_output("#{bin}/flyctl version")

    flyctl_status = shell_output("#{bin}/flyctl status 2>&1", 1)
    assert_match "Error: no access token available. Please login with 'flyctl auth login'\n", flyctl_status

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    assert_match "Create a new Fly.io app", pipe_output("#{bin}/flyctl mcp server", json, 0)
  end
end
