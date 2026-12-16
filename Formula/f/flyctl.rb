class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.36",
      revision: "dce695713e839890b12d39d047195fdbec1d5132"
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
    manifest_sha256 "866ba6d34ae6c230ecaf4f139c7a3d1b7381e7d95b748219ecd2c8bf74a07d3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5a25ee1d60214778e08864dacef3d85c1eccdf3a4624ec3410a33bd3549150c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a25ee1d60214778e08864dacef3d85c1eccdf3a4624ec3410a33bd3549150c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a25ee1d60214778e08864dacef3d85c1eccdf3a4624ec3410a33bd3549150c2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a84f3f87dec2fb50b0845e689d9aa11b4d152501a0fa1abc8ef00c021b8c4ce8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ba2fab8cece4ca68b2dbb10a362a121c84d75556329d1f8f659ade7cf3aece84"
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
