class Flyctl < Formula
  desc "Command-line tools for fly.io services"
  homepage "https://fly.io"
  url "https://github.com/superfly/flyctl.git",
      tag:      "v0.5.46",
      revision: "975b402e0df723a482a2df671c402c37ccf8b395"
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
    manifest_sha256 "b26ad73303d04fcbf0c49aec07f68338f1452f4d4694aab8ab58e242471d016f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3fcb408056c47b8078bfcc376b7c38520211e2ff55e78d3acaae7df9b1a08b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3fcb408056c47b8078bfcc376b7c38520211e2ff55e78d3acaae7df9b1a08b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3fcb408056c47b8078bfcc376b7c38520211e2ff55e78d3acaae7df9b1a08b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "af01091443c866c31044fce10b32f44c281f4a8b92321093a580464a520d90f5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "35b37df2dce59df838a5cf2a68e525e28fca9523871436e1f81ead7944e00304"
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
