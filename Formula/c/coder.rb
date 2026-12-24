class Coder < Formula
  desc "Tool for provisioning self-hosted development environments with Terraform"
  homepage "https://coder.com"
  url "https://github.com/coder/coder/archive/refs/tags/v2.39.9.tar.gz"
  sha256 "85b245048aaa3999726b6ce6675c78210c1ffd7d191eae01469fae1c803f517e"
  license "AGPL-3.0-only"
  head "https://github.com/coder/coder.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c4487194dee548237c142d21b940de42058d66474cf6a38e812a95f9a5afc08c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6054412cdd351cc608e0354044b3b660d28516cb7487de3086525b517c73ab0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c05c009c3e85255b73d9eb5aa5cfc5297a7678173802f1e73a034a5df3412895"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6c7598e7e2d7ed12105671d5fa562c372518910df2e29a911c0dffd069ade8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c2756549cfba6985d9f58fa50a82884b0bf7d042359b066035114411faca6f70"
    sha256 cellar: :any,                 x86_64_linux:      "56f6956d22e0fd944de2fa3ae520c77f3d0cc41144fee708f580c314f118ba40"
  end

  # TODO: unpin go@1.26 when coder supports go 1.27
  depends_on "go@1.26" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/coder/coder/v2/buildinfo.tag=#{version}
      -X github.com/coder/coder/v2/buildinfo.agpl=true
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "slim"), "./cmd/coder"
  end

  test do
    version_output = shell_output("#{bin}/coder version")
    assert_match version.to_s, version_output
    assert_match "AGPL", version_output
    assert_match "Slim build", version_output

    assert_match "You are not logged in", shell_output("#{bin}/coder netcheck 2>&1", 1)
  end
end
