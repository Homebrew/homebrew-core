class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.24",
      revision: "f096696bfa04616588b37c7d96be62da52c3b8a9"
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
    manifest_sha256 "8461b930aedeceebef16ffee9f7ebc6065ebcff06177e662f561cdb21d5daeab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1762e18863b868e7dfd296d836458ff16ae506e6a9310aa655567ff2104cd3c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1762e18863b868e7dfd296d836458ff16ae506e6a9310aa655567ff2104cd3c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1762e18863b868e7dfd296d836458ff16ae506e6a9310aa655567ff2104cd3c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f85ce9ecc3bf9e641bbf24bbbe9207246c0fc8b75f5b086b5672310e70724676"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "237569f3f2b544a399a25c99a91aa21d2f9cc208c378022d02ce8e6f8eaf04f9"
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
