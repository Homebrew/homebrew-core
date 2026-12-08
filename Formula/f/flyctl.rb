class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.29",
      revision: "4bcf7ff28d92bae0ec3e6b3d9ac8d584e94803e4"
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
    manifest_sha256 "a75ef59b70bbeef6f18af04a11680bd30bfc6d0b2450f7845a8ddd41bb1d11cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23e30e44170596bd2192f32eae446df8077479362eed48584fc79ad69316f82e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23e30e44170596bd2192f32eae446df8077479362eed48584fc79ad69316f82e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23e30e44170596bd2192f32eae446df8077479362eed48584fc79ad69316f82e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "971b9780239c17a9cfca6d2a481b6a670046487bb6c3456056975a21adf2a02b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "11f2b412e94c760a5fa983284d7cdd4acf4dab2d9d81a842be80f555cbf23118"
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
