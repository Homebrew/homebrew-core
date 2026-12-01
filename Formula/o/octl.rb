class Octl < Formula
  desc "Modern CLI for Outscale"
  homepage "https://github.com/outscale/octl"
  url "https://github.com/outscale/octl/archive/refs/tags/v0.0.37.tar.gz"
  sha256 "c39fcf1ac4fa825f5c05d56a3252f3aea221d25d62c8461a33cf59d30e2601b3"
  license "BSD-3-Clause"
  head "https://github.com/outscale/octl.git", branch: "main"

  bottle do
    manifest_sha256 "fce2a7fe26950eeda5a0de3b1ff82104cf028bf0a52aa8ac607bb0b0f73e1ef4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b572144317b3af39c51813abed3b89901106b35001f1a65f45a82deced6a143"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ebb6155cfd94591f2d84b9789d0b75819cf18dc526559d88a703660e3ff88b9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44915a8c0a96a748ba61fcd5c795e7f587dfbb9b83b6101cc42dfaa327b5d0e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ebecc6e72bb9bdbf433850ca09a348c5040df2bba20c47156d66719cc1197d0"
    sha256 cellar: :any,                 x86_64_linux:      "8d676b2ccd347ba9aaa9f75f5a0de673aa6e30d3acee0f92b9587aab62212636"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/outscale/octl/pkg/version.Version=v#{version}]
    system "go", "build", *std_go_args(ldflags:, tags: "homebrew")

    generate_completions_from_executable(bin/"octl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/octl --version")

    assert_match "One CLI to rule them all", shell_output("#{bin}/octl 2>&1")

    config = testpath/"config.json"
    system bin/"octl", "profile", "add", "brew-test",
           "--ak", "AKIADUMMY", "--sk", "SKDUMMY", "--region", "eu-west-2", "--config", config
    assert_match "eu-west-2", shell_output("#{bin}/octl profile list --config #{config}")
  end
end
