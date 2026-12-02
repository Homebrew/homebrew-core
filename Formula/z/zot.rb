class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.96.tar.gz"
  sha256 "7eeceeadb1d7cac27f74b95ede000a0e3bb8c94974ffc9a3a0ad9f452e8ad1e8"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "3a349b63ccef6c9ddbfc86ef821c0afed60c56c33da61d27c30cceaee325fa4a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12b9a07e6361e2a171b25b76d93af7958776889339fe99d132a3933efa718c57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12b9a07e6361e2a171b25b76d93af7958776889339fe99d132a3933efa718c57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "12b9a07e6361e2a171b25b76d93af7958776889339fe99d132a3933efa718c57"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b08bb750a058c6ab5b4e521dd8098ea90c8b0d9f6b2de2b82645cf964880533"
    sha256 cellar: :any,                 x86_64_linux:      "760b59128daa58989c750582d6ec71ca1e28f9a91f692790148d4e1b60dd8d01"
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
