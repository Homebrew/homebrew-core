class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.43.0.tar.gz"
  sha256 "385efe96798a56aa7d73947669103fd1cbde9f0c068510ae7e843f70be0fdda4"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ca358e5fa37c6e65f39d253dd78357353fe9dcf07c570082f2383837c164d962"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc91b611c55c60bf253720b89af2fe7c8615bd0a7fa79e7a49d14cfbd4c8f057"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc91b611c55c60bf253720b89af2fe7c8615bd0a7fa79e7a49d14cfbd4c8f057"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc91b611c55c60bf253720b89af2fe7c8615bd0a7fa79e7a49d14cfbd4c8f057"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f0091e270daa59330fb05b96f901d69902d5f92c147a3dcca453643017d0f390"
    sha256 cellar: :any,                 x86_64_linux:      "fbb9cbca9b9bab2acdd07cd6df665d408890876a8322e38a1d10cf3a35b4774f"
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
