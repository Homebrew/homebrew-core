class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.38",
      revision: "5b6579e337f76c7c031c8fbeea2436c7d4efa052"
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
    manifest_sha256 "7083df543905f196b6f7d97993e91a61d19fed3c9a129b8b398417c0dd31a18a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "115d03c053b72631164f843393f7460d87c4a9fbba915117b4a26bdb825b8bfe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "115d03c053b72631164f843393f7460d87c4a9fbba915117b4a26bdb825b8bfe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "115d03c053b72631164f843393f7460d87c4a9fbba915117b4a26bdb825b8bfe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ff992a53090e763e5b84b91bf2d21ae1ff22e7ea5391d0c727872db3083d5e46"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "17eb541f63331c481b4e02858c59fc43723e46ad439e19a48f61eb4dacd6d6f8"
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
