class HarborCli < Formula
  desc "CLI for Harbor container registry"
  homepage "https://github.com/goharbor/harbor-cli"
  url "https://github.com/goharbor/harbor-cli/archive/refs/tags/v0.0.29.tar.gz"
  sha256 "1e7e907382ecf877b0fc21e28c6f062dd5a5c1a39e6e2d7fd00a4399c3c5fc44"
  license "Apache-2.0"
  head "https://github.com/goharbor/harbor-cli.git", branch: "main"

  bottle do
    manifest_sha256 "03ebce230a66face609af63d4b33f00f897de31c0d58209a3a11a1f064ba94a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2363fac4f0190c0cb3e9270a398eb8c5c00785e0bcf2a2c135b881e8d9682a69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ae2c8e1de0a1d9f28d5c90a8662cdfee553a5ac42c69d3aa58a3b6b295c2d7c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d1a86c87ff988dfad231c5f7c1fac10568843a94973fd78b453088b6d4f083f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44139ef64a51241215e5c37e3976a9b39b9ed5e4830591448d0b734106886f32"
    sha256 cellar: :any,                 x86_64_linux:      "1f955dfaec0eaeabdd4dce5a8d7850ed59f19ec7ed7e4b7fed6e29953b053764"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/goharbor/harbor-cli/cmd/harbor/internal/version.Version=#{version}
      -X github.com/goharbor/harbor-cli/cmd/harbor/internal/version.GoVersion=#{Formula["go"].version}
      -X github.com/goharbor/harbor-cli/cmd/harbor/internal/version.GitCommit=#{tap.user}
      -X github.com/goharbor/harbor-cli/cmd/harbor/internal/version.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"harbor"), "./cmd/harbor"

    generate_completions_from_executable(bin/"harbor", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/harbor version")

    output = shell_output("#{bin}/harbor repo list 2>&1", 1)
    assert_match "Error: failed to get project name", output
  end
end
