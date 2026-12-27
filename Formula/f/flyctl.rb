class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.42",
      revision: "0981b87b488941b0267b29c861ad3d97661267fb"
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
    manifest_sha256 "a942f300aa55c05cdf7eed8bb83ab605c16cc50bd6d6ccd113a35f3956409a84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0fed405c100900e7e117e145b961761856be95122c670e2339c304f9c777a4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a0fed405c100900e7e117e145b961761856be95122c670e2339c304f9c777a4c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0fed405c100900e7e117e145b961761856be95122c670e2339c304f9c777a4c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "530225ac3047d6490b978b2ad5d8c08c7b6ee660855cccd911a92f2f6b9cbf25"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "675844df1b9349c745f8c05140c2c33c6c83d751f5f62d8b57eb8d2a8f4c0b50"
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
