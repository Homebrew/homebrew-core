class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.39",
      revision: "0807e8beba95bc11b85f0ea2e7f6c306a56bc6a3"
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
    manifest_sha256 "33c525491b1ff75a36946ab8a245f7cb3621e323ada699f3ef38f534d1a10724"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ee3eedc2bea5b78fbdddaf9f4c29933519988b767a4b23f6703c340306f9ca2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ee3eedc2bea5b78fbdddaf9f4c29933519988b767a4b23f6703c340306f9ca2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ee3eedc2bea5b78fbdddaf9f4c29933519988b767a4b23f6703c340306f9ca2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "528dbe1a1ed54fa56d5ead6a0cebd0191200f69ae8aaaf3605ea14f90fe74234"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "13d06ffdc46bbda39aaa31756e533b810742ef55888a1d2ba10fd7d47d0ea11f"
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
