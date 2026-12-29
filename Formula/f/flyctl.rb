class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.44",
      revision: "729871bd9c87e877b26b5906ad3d2af08267666f"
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
    manifest_sha256 "973afff5308d560f363b2601a97bc686fd08f89c2e120968dd3a52cf7fbdef0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9fa2222788ca39e4e5aaaef0d97cf3b99f5370d813d6b16330bd6b51f73c6eeb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9fa2222788ca39e4e5aaaef0d97cf3b99f5370d813d6b16330bd6b51f73c6eeb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9fa2222788ca39e4e5aaaef0d97cf3b99f5370d813d6b16330bd6b51f73c6eeb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "91bd5ef77778390133be7d88f3103ef3bd680c721da5791d2caa5911458cca54"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "33457e79ca72dc1a262ace8e947d8c9a432f62824200395f96811cb179067a4a"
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
  end
end
