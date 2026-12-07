class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.1.tar.gz"
  sha256 "fb7d1c61896b648961a5ba389de7b3b9c449dcf6005a1255ae74a6e5a9df8afc"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "be9decd2b45f36adec74e72ac76595222520a9f1cb520cb265d59fbd56d21bfb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08163b2d03f7915f6d782a68d8b05fc351734e5e37b19bd49241f19055cff193"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6aaf65f978318913d06b3fb51cb0d36566d22a2c5bc40c11ced10910c94c72a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7eb55b59a11e5b65ab6f69d36a2db5c7c6003310774ede5f5160aba658c22989"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b65f56665ed0f62216cf51918e32b38c785e715ad1dde78443c03108631de2b3"
    sha256 cellar: :any,                 x86_64_linux:      "d3f8c645be5b424b70ebc1c29840618015f3c8de6de5d867d44b74121d2fb74c"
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
