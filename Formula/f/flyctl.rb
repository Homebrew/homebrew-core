class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.26",
      revision: "df158eb17550804849446393c21b7c922b8274ef"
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
    manifest_sha256 "2e8920eb76b7d35c2cb9804eeb163a24045f72cd740c9b937f679307e157f37b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82d3bbc909cfa8ef40db8e5994b4a1c2acc734352178cde2c5a8649d8817df04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82d3bbc909cfa8ef40db8e5994b4a1c2acc734352178cde2c5a8649d8817df04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82d3bbc909cfa8ef40db8e5994b4a1c2acc734352178cde2c5a8649d8817df04"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7879e0a12ef5a1a8c82db5a62775f3430686811fde974ed88c8e26cb5412e0f8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ab299cee109c258ff185d0d45af92173d417639dcc87404f46f9496455154ee8"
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
