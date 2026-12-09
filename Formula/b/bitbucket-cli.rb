class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.42.2.tar.gz"
  sha256 "5fb5006131d9e7269be76e4832f0038686927fa5759fd66c738105c77090d5fb"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "5d95d0d2f0e55eba589767e1bb1137e4352f3f14aa5564afd9ca35442f530d44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad885aed0a18f52434cf86bc5efa70ae2dc7071c58648fe82834e2faed11bb62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8346fa81ba6ebe24e76268c249b4378395456f05fe45b7a7c46dad6881ff360d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b0247a96c68caf6d97c0b01e10a6ab0dc0414c67cbec7c886b119f453247839"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "84302f801fac44efcdc1b60e572e67090f391ae3e7d1e029b87e2698266d0d7e"
    sha256 cellar: :any,                 x86_64_linux:      "982b2eae0fdaa65e44e35c32055097cb634c9c0090c8e00516d1ac1167c36e35"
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
