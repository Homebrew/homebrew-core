class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.31",
      revision: "8b9ce3f0574b86f966db9c26d8dcc279baf45734"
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
    manifest_sha256 "3a9314ba725468fe41065c85369d5b9efa16decf4588d8cb1f3de2be7ab60abb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "099e64b3fbcf0b9e214a20dc75c8c5c3703fe15bcec8d6370602b149345d3870"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "099e64b3fbcf0b9e214a20dc75c8c5c3703fe15bcec8d6370602b149345d3870"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "099e64b3fbcf0b9e214a20dc75c8c5c3703fe15bcec8d6370602b149345d3870"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4869b4792c345f3380834661d89710d2b00096fd15117294cf8329a359811cd2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f2be908f921c63be8a4b4092de179b69ef9aa625fc86bacfb6efcf4aba42f79f"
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
