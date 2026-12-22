class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.13.tar.gz"
  sha256 "6cbe73d99b071b418f24670477d907cb9f1f256eff3c8c824253615cfbb47f08"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "e586a8d556bd1ff5934fd4fc7d53055610c870699b90bea6098fe607c42e4dbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f81d839c58b907935f7faaaac9d09e9ba34213a5f92ba04b211126e29f64b59a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f81d839c58b907935f7faaaac9d09e9ba34213a5f92ba04b211126e29f64b59a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f81d839c58b907935f7faaaac9d09e9ba34213a5f92ba04b211126e29f64b59a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e964f0a03525850c1bcf29b93ce92bbb558ddac56f2debd19bedd85720f82c2"
    sha256 cellar: :any,                 x86_64_linux:      "00c54fd3ffdebad9ea723211f1d580cff5ef23d5a309c99510ece3bfaecbeace"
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
