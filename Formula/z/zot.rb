class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.12.tar.gz"
  sha256 "aafc2c7407974963a0a9916ee0979530451028a9b6ee0bc724fee3b0814cfd5d"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "3fd41b271d208fe3cd26b3c781b306620f4da8f3fc2c38670fcde050d9e85f5f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6c55fe957900bb5f4886b030614e862f7bbe175d24b905dd12a73d4bc9c56ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6c55fe957900bb5f4886b030614e862f7bbe175d24b905dd12a73d4bc9c56ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d6c55fe957900bb5f4886b030614e862f7bbe175d24b905dd12a73d4bc9c56ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e3be7cc197b831bcf52500bf0b1657df2d85d033dd0a73d585031661924643e"
    sha256 cellar: :any,                 x86_64_linux:      "8424d656de5751d444c634a0d25deccd3071a8aa87953c0f91365e2f92a826e0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/zot"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zot --version")
    assert_match "zot: no credential for anthropic", shell_output("#{bin}/zot rpc 2>&1", 1)
  end
end
