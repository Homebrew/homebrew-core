class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.46.0.tar.gz"
  sha256 "3e3a0790976b95a913d35519a12add0c5b8d966ec13fbd0368c1cd19f5cd1290"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "83a933dfaf5649526f161e1a907a3a6c6f5e77d2fccf1a304fb1739e2631106e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad3e62cf9239b91ba6bed58560f79bc49dc47b0b335abd2a4dd7c14f2bb87b19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1088b4e062b4696c35ca760ef721f0b9b322b0e4b1c24aee1c5fde1bda3a0ecd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa3d7f9c5128dc56f9f5959b08f7901b4d53808c12cbcb70440c0b5922a8c6d5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bec5f5ea35a2be171313717ca25755070e17262dd7e20523ca35e910dd7a5ea6"
    sha256 cellar: :any,                 x86_64_linux:      "8511b68d9449e0821d31fb0e58d7d39978e4ac57cfcfc6123b2f8c703dd46622"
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
