class JiraCli < Formula
  desc "Feature-rich interactive Jira CLI"
  homepage "https://github.com/ankitpokhrel/jira-cli"
  url "https://github.com/ankitpokhrel/jira-cli/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "04b5f913da7a9bd4006da80084a4172e8aefebae3b54600fe53f8eb1267eae9e"
  license "MIT"
  head "https://github.com/ankitpokhrel/jira-cli.git", branch: "main"

  bottle do
    manifest_sha256 "5c8426ae004fb9e9c6bbeee2f8c91fad6b4d18bf5e7f0ef52e0d9794bd1dff6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48a3a317aa764bf37641b9fae5be6f154853510b290a31ea7be431b8858fda59"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60a15d8fba1eb9bd5a4b4ca1ce86cfac5a1ff1a3b1eef77d8304086260e90fa0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cdd6ad4abb2845bd46c0c62364b6a42bdb1381875d1c38a7f7d52324493a3e64"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7cdc5d57541cf624771432331884e5bf66ae44411ae1411830da19482f95cf3c"
    sha256 cellar: :any,                 x86_64_linux:      "192792520bfeedbb074c8609fa37262707c3243635c02218f0e256c956900fc1"
  end

  depends_on "go" => :build

  conflicts_with "go-jira", because: "both install `jira` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/ankitpokhrel/jira-cli/internal/version.Version=#{version}
      -X github.com/ankitpokhrel/jira-cli/internal/version.GitCommit=#{tap.user}
      -X github.com/ankitpokhrel/jira-cli/internal/version.SourceDateEpoch=#{time.to_i}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"jira"), "./cmd/jira"

    generate_completions_from_executable(bin/"jira", shell_parameter_format: :cobra)
    (man7/"jira.7").write Utils.safe_popen_read(bin/"jira", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jira version")

    output = shell_output("#{bin}/jira serverinfo 2>&1", 1)
    assert_match "The tool needs a Jira API token to function", output
  end
end
