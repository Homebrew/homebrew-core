class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.41.0.tar.gz"
  sha256 "303755a9f8341eb1a4afcc6bac6d4bf42c6ead4fee54fd3bfe70051305c3db44"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "8cc0c52cc8d1256c6482de8d016e969a5081daef740eb57fb4f0c43e575d732b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6e78fe769d9c151995a9fe219dfc50d5e1dbf3746b43e833adfa7f11bea07d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6e78fe769d9c151995a9fe219dfc50d5e1dbf3746b43e833adfa7f11bea07d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6e78fe769d9c151995a9fe219dfc50d5e1dbf3746b43e833adfa7f11bea07d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e69fb9fc1d640930086d38bda3ab57d92ef067570d77e8fad30dbbd22cc10bd6"
    sha256 cellar: :any,                 x86_64_linux:      "ccbeb22dfb163bbeb08526951b8c3310baeab6066864c6ad02f9f2d25d2573c6"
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
