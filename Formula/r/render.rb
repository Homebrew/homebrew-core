class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.46.1.tar.gz"
  sha256 "3b1c92b8c1860e76b3b787970c646c287eedc01fdddaba5f677b6d1b9afeb654"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "cba1f4959d241bac78b2a0c6c7d978277f27776987892a0f9b58e5af11734f23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89a98e8df4d38a68474e761baa78df3282e43b34a3c7ea531af81c41d45aef33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89a98e8df4d38a68474e761baa78df3282e43b34a3c7ea531af81c41d45aef33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89a98e8df4d38a68474e761baa78df3282e43b34a3c7ea531af81c41d45aef33"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eff526fc8c22835afb72ea980198dd1b1a400ba654cd008a87137adba8937e68"
    sha256 cellar: :any,                 x86_64_linux:      "504866944a141e04de06d2a16e9ad6bfbe58fd0854beab9d0b858606e0b9602e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"render", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
