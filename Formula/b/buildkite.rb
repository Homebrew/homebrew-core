class Buildkite < Formula
  desc "Work with Buildkite from the command-line"
  homepage "https://github.com/buildkite/cli"
  url "https://github.com/buildkite/cli/archive/refs/tags/v3.72.0.tar.gz"
  sha256 "1ca62dde75d5c69400447d25655f29c57aab470b33e0c2e0a018fe17bc089894"
  license "MIT"
  head "https://github.com/buildkite/cli.git", branch: "main"

  bottle do
    manifest_sha256 "14b7eb6335eccc773f01803bd487176f12a27334d5c4f5464249d64bbb2085e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6f2bdf1c3fdbed69ca24c86e7e07c64a16630b3dc2ab5317c6ba454a2e0ed500"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f2bdf1c3fdbed69ca24c86e7e07c64a16630b3dc2ab5317c6ba454a2e0ed500"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f2bdf1c3fdbed69ca24c86e7e07c64a16630b3dc2ab5317c6ba454a2e0ed500"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38dda114f4b742c59a9ef2e11bb438a16bed3c0f0f0af17695ea2e0c767507c7"
    sha256 cellar: :any,                 x86_64_linux:      "353dcabb934648986507d3d408325b5a0a9c1f65d672cc382bee5eb558062549"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/buildkite/cli/v3/cmd/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/buildkite --version")

    system bin/"buildkite", "config", "set", "output_format", "yaml", "--local"
    assert_equal "yaml", shell_output("#{bin}/buildkite config get output_format").strip
  end
end
