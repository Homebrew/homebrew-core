class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.33",
      revision: "02d4546e675f8b807ce24ee27845cda660f0365e"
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
    manifest_sha256 "3558853aba4ffc108d6d487d9a365c72d4e3155de32ce982dd4f06f8f12a242a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fde119371c6c021cd4cb1358752a85735779a132fb13ce38fcdf7d168bc6910d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fde119371c6c021cd4cb1358752a85735779a132fb13ce38fcdf7d168bc6910d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fde119371c6c021cd4cb1358752a85735779a132fb13ce38fcdf7d168bc6910d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "88db8e30cca7d8c635dd8c0a35830fa6b67c65a7c13340fbc0a7a215ff30fba0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "927899fb0d9c65943a5b3637dc528129f7b8a9ce760edaa3085e8fa1319a5f3a"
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
