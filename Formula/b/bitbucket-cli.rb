class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.47.0.tar.gz"
  sha256 "768a0da7e9b89915cf14366a6caa3687879c16d5f3e68afc8d574b420c50c374"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "0ada5ff479a531bea952f937ee11314e42bfbb308cde0ecb2313e171e1bd4ba0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6da6545bc66f7c465803ed2f428d0593e8f4b8bcb96cb8f9a9adcd3880af8de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "387cb326634eb4aa2d3b2e9012d2fa87b9dd497d5bfb0a630466fcf8ffeafbd2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "583eac89ff384e25f4175e641b7c5856747011a715a9b4d95520bed374b301e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b6c752d7a6e64e0e26e9a28d6553457f155295d324fb8eed1e6566e4a992dd3c"
    sha256 cellar: :any,                 x86_64_linux:      "6a2542bc35225bcbeebf53c9bb18fb6c30378118fe68bddedb78ce7e572993d4"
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
