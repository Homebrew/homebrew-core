class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.8.tar.gz"
  sha256 "b4918ccda59c5335a9a9146a62ebe597e607699d85f74f66b06cf4f897d2e8ad"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "bf6eccbe7cedf792c68b76b535cad4b77dcd04dd718f0ca1af53f685829dcd23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f2996c648b34b1f89b6f4ad5f5954445dc387e040dec5c03b221f513bbefd73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df770e0b12a0444b833306d225678a2ad5c4e215a3efcc173ca7639b6a40ec69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb807e407c88bc44c19849a7e2aa878153e75816b4b4868d6107bd23ddae229c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f861043dc9ef59218ae81eb3702d16315073248ca3f041b8f4c8654af159a19"
    sha256 cellar: :any,                 x86_64_linux:      "31b70e534fee811f0ec63a01f7e953cb6aafd71ab8c02f628f6474c395e4bef0"
  end

  depends_on "go" => :build

  conflicts_with "bkt", because: "both install `bkt` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/avivsinai/bitbucket-cli/internal/build.versionFromLdflags=#{version}
      -X github.com/avivsinai/bitbucket-cli/internal/build.dateFromLdflags=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"bkt"), "./cmd/bkt"
    generate_completions_from_executable(bin/"bkt", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bkt --version")
    assert_match "No contexts configured", shell_output("#{bin}/bkt context list")
    assert_match "no active context", shell_output("#{bin}/bkt repo list 2>&1", 1)
  end
end
