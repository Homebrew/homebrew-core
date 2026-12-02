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
    manifest_sha256 "baee7fe0d31da894c0e386ffead91ee3410ebd1767a6fa6b39bb4b8037e10669"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23bc8405cf7156d9edade6d7a8b03124746027dbdbfcc3eab1735b8fe7da90a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23bc8405cf7156d9edade6d7a8b03124746027dbdbfcc3eab1735b8fe7da90a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23bc8405cf7156d9edade6d7a8b03124746027dbdbfcc3eab1735b8fe7da90a6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "837bb72ea6a78ba951fa775a4beeddf1be25f9a10b8be74d73982c0d184a0384"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "54f6a5b94788328cfe89586474f3676768fa9332bbf9ec83ca460b2d6af8271e"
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
