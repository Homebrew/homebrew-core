class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.7.tar.gz"
  sha256 "54cd33cec9ef39bf11805eb8d7d3e3c9b6cd20a223945b357474892911e33818"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "1a739b2a5429e874988dd22588414d7106673b8beb5fc2092490e830754491e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d565fc8f98f0576471586c63e4ac64c54166eb67e69698d7ccf88dd7522b020e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d565fc8f98f0576471586c63e4ac64c54166eb67e69698d7ccf88dd7522b020e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d565fc8f98f0576471586c63e4ac64c54166eb67e69698d7ccf88dd7522b020e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "935c4001772971ae0a493aeb46df9ea1b9c849341db22ec38030ce3d93275f75"
    sha256 cellar: :any,                 x86_64_linux:      "517fcaffa020ab2cfd6a1bea379a64c1785e3926d81cbd74dec3ee41dd563016"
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
