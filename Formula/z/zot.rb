class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "c35783ecb438f9ae2a298043af586abc093dd11f3c068b5230e65d50e35c088f"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "b54bfbfdfba52d02935c696876745ea4c87d0fde7ff999e10a616308ba5a23ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8aa22caddc65486a4972aa31b21b3d2359a2481260a675f89eab1397330d614"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8aa22caddc65486a4972aa31b21b3d2359a2481260a675f89eab1397330d614"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8aa22caddc65486a4972aa31b21b3d2359a2481260a675f89eab1397330d614"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c6bb6b24c6d6a8366c97a411998ea1059afd8de424f7e6bfae0f590a00657495"
    sha256 cellar: :any,                 x86_64_linux:      "4a688a909dd657dc521d66fef4dc7c6cbed05dc11fdbaa46b7f81a98d60d7eeb"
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
