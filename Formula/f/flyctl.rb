class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.37",
      revision: "25d0cd26c67a87b7c2b6bed2dd105460ec965b72"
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
    manifest_sha256 "4889d9e44eb108d99052f3c943c8cea8f0e001c748f2c9b680881fa89d0615a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1544e1233e612295d9a09f55770d48c4d51150512cfc7bf7c79ffed03207d92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c1544e1233e612295d9a09f55770d48c4d51150512cfc7bf7c79ffed03207d92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1544e1233e612295d9a09f55770d48c4d51150512cfc7bf7c79ffed03207d92"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8466b4f53f9969bfca324c0d554ffa357109955125813e444d9190cc6bbf4d2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5f40b5589f34414f63b7ba11194b67427b9b682aaf038cbb2fed4912855fcb8c"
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
