class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.20",
      revision: "9dbe71837ad85be12e86b4f409d00c8823ddfc3b"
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
    manifest_sha256 "c6af148c75abf20d0d5f36549705f3b47873fe7b4a8d74ef7049d74ed9b70fa7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8741f19c11c5b3a3b389ed72694492a4fb6b30df49ee903e684cbc95373a8379"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8741f19c11c5b3a3b389ed72694492a4fb6b30df49ee903e684cbc95373a8379"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8741f19c11c5b3a3b389ed72694492a4fb6b30df49ee903e684cbc95373a8379"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0011401637c5cedce4d7c8527ff00223ed09b97b1202db639b79966a0bc35304"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e8f13d2ebcaa8c9fbb94e9cc666a1394d12573001bb3a22925332d25d777540d"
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
