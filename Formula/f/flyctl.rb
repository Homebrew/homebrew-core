class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.35",
      revision: "89f04d53ae5dc86130731ff323a8264e8e6f2681"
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
    manifest_sha256 "7734b24bd725186d27df4942eea89c335a7b155857b99ad3e2ed40f10f6bc2eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41eb92a96da076a322ce6dccf2877e19acd752e843058177f9bb357ab3990fa0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41eb92a96da076a322ce6dccf2877e19acd752e843058177f9bb357ab3990fa0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41eb92a96da076a322ce6dccf2877e19acd752e843058177f9bb357ab3990fa0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0317eea561172494f105579f84e445ae59efca04680a69be0331cabca224e2ee"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8c1944f1e0d3fec2b59f74803c4772a695ca06c72b1c69eac92d9e58742d66cb"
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
