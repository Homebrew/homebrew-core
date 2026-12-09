class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.30",
      revision: "71f61fac852656f9fa9aa658618a211d9da1f144"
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
    manifest_sha256 "d94d87c10b0d669bcc6438eb1009dcb23e4b466c4a1035590a15a1d31172ff02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad42a6e33e5eaff3d53f64deda960e702f1c84a417973af261e6c98b03648ff6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad42a6e33e5eaff3d53f64deda960e702f1c84a417973af261e6c98b03648ff6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad42a6e33e5eaff3d53f64deda960e702f1c84a417973af261e6c98b03648ff6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "527f33d2c0ee2463c526c3bd2eb86e986dc8d778e53bfe63dd4d6fe93f5ce439"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7891726b3c1cb252679d99a30acfc6af7c339477a75da522a8d4e0b279e11c07"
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
