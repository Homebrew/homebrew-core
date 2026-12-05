class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.27",
      revision: "2bf5bda96282ed9093b0e2c8c490244d842dc1ba"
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
    manifest_sha256 "9e28702a675b2b051deb6c99d9d2610578a85a65d4b1e5bcdf37331ff6c1dbbe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf49e1e390ff3c54c27b744a5c7199561b0c9270825f2e2c7c44e0f653aacba8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf49e1e390ff3c54c27b744a5c7199561b0c9270825f2e2c7c44e0f653aacba8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf49e1e390ff3c54c27b744a5c7199561b0c9270825f2e2c7c44e0f653aacba8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8962b3b55969610e075c51ca01262735a59b5f41f7817b022b25e921a2cd679a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "33fcce2cbea78e3897815fc8b7c6c50b49808c7a46e4888bdf099e313d2c572b"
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
