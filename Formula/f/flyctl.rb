class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.28",
      revision: "47ae012ff639de635771d9300e41f8113d6ff384"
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
    manifest_sha256 "352a0ebf5372bda7ff4154009f456609b7ac6c8165d1ac2b57b5f89911e97f80"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe1b0b37526ad604c7e913e93e1795c6b345261ad9e82a4d0b7e6615998a2e89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe1b0b37526ad604c7e913e93e1795c6b345261ad9e82a4d0b7e6615998a2e89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe1b0b37526ad604c7e913e93e1795c6b345261ad9e82a4d0b7e6615998a2e89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4c5813420c9375a8fa94dc0ec28b40efb16bfd4513bbd14bf886c427a118cf61"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bf9ccd8199ed4f0bf7817295b4ab914ac02dd6b4bc6a6273c9082b62ca0ec9bf"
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
