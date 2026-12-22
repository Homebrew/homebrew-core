class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.46.0.tar.gz"
  sha256 "bc7a8c3191486b31e3ee4cad1dd5ba5a393b58d774c9d39dc100fd8c96700b10"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "2f7e2796883aa1ca224eefe1ab3bb7ace94e4d576f2fbe4b5fd43f2ff02de1fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d64c60842775f2bfcee5cb2ec489285741c2509ca2a8e7a9cfea638c87073e0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d64c60842775f2bfcee5cb2ec489285741c2509ca2a8e7a9cfea638c87073e0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d64c60842775f2bfcee5cb2ec489285741c2509ca2a8e7a9cfea638c87073e0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a03e5092372ac87af9a94a73afd076886a5413d2af446cb38fece6ae2761f677"
    sha256 cellar: :any,                 x86_64_linux:      "53fcf141b9b9f3b8c7ce0be75969716f368fdfad6676889ca3dfabdac261edec"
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
