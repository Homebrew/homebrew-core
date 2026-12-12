class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.5.tar.gz"
  sha256 "6edef22e497084c1d24635532440ea35a1a81082d722984433d0be2d84987538"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "3c1aee7ed5e72cbb78dd92c57e6dca0d077ea36c47891e94d3e9cd41850e3e96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8295451ddccb0a4e2ddfbfeea9dc271161dc03ebac442acc01f659330a1d5111"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8295451ddccb0a4e2ddfbfeea9dc271161dc03ebac442acc01f659330a1d5111"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8295451ddccb0a4e2ddfbfeea9dc271161dc03ebac442acc01f659330a1d5111"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9958836b08fe52488f58728bc9716fdea9bc553b4916c568a1dc342a8f71c61d"
    sha256 cellar: :any,                 x86_64_linux:      "fcfbb809fd3e3f7bfff2978d33aa1882e15e46e705892c175709bc630edd71d2"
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
