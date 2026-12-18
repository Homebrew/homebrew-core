class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.45.0.tar.gz"
  sha256 "016c6233ff096db688fa7ad8387e196fcedd6b3dd3b254cb1f7adcb200bb7905"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "03fad2593f5f24f1c06788c52a8dda7a3ab45de38dc4c43dab97718e39b60961"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "229b440cb0d781ddc8d4915e475fbd874bfd205b22d8f6052831187532d904bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "229b440cb0d781ddc8d4915e475fbd874bfd205b22d8f6052831187532d904bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "229b440cb0d781ddc8d4915e475fbd874bfd205b22d8f6052831187532d904bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61b7c2b6ed5881e4d9f378058e7ac29858d4d06a5cfa2124a85c38e2f11df87c"
    sha256 cellar: :any,                 x86_64_linux:      "b47d991691ff0602f8c694d31184da6ed01c6ba443e1673bc3ffab823c4ad6b0"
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
