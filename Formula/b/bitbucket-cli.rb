class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.5.tar.gz"
  sha256 "53ef014c91e1fb6feee512c200263c41011ea470ed4ba3fdcf836a59b2e72328"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "2f49e3130f6a5033f4afc1504827c0364aa1d2cf22ecdd1fb96f889b0dcac20e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bae2565e163afb8d577d6abb8eae6cdcd64cae89922972878a7dcda42aefacaa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ffce1ab551d156e0dc03bf9ebc0e0817573da04848f6273514fbb297f0b747be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "46b0cead1d5804efcd2a3532079e48b9c41ef4af63d3c67434bc7d8f6da22900"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f69743ab6592bedcce905b38a4b1fa1fb5931768b00e81394daa12f8d707aa1d"
    sha256 cellar: :any,                 x86_64_linux:      "7d3ef2b691e698fd623f3ad02e5dd3271237ae99a3162f835051cd3011876279"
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
