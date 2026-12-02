class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.40.0.tar.gz"
  sha256 "1f7b9979e5832f317b71c4be871ddd06c4ad67c5387490fbc85b2018fcaf771a"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "cbc0c0b67cbd922d805d17bb9094fd6b51259a5b5dd156c1eb441e8a6133bd8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ebff610e33ed4cc43ae51425c4611e0fad7f8a93730249634ace2eba37a47480"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ebff610e33ed4cc43ae51425c4611e0fad7f8a93730249634ace2eba37a47480"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ebff610e33ed4cc43ae51425c4611e0fad7f8a93730249634ace2eba37a47480"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1b1df7cc8ad181f9e7eb8a72ef47e885208cbe102936110167cdc73f53ff93a4"
    sha256 cellar: :any,                 x86_64_linux:      "c1765ca598e8f5d96a734c9cfcbf1031c9688d23492834e28cefa20d76c18be3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
