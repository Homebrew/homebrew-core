class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "496c00a4c817110bde78c3dd8d94c5ff4cc373041b2c05293b2000060f634f42"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "10ccb6bab8795d9256c59dacc0fbc5fd07e8790b5f3003f98c80c17826807cf6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cde78ba9732a1f08132b2860f965118fc7cdd08f2dca600c8049b8a95174253b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cde78ba9732a1f08132b2860f965118fc7cdd08f2dca600c8049b8a95174253b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cde78ba9732a1f08132b2860f965118fc7cdd08f2dca600c8049b8a95174253b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "de2e54c86dcf058cbf84176527af6871364024e50e785532c559cab9c5808b16"
    sha256 cellar: :any,                 x86_64_linux:      "a9e6d8198d5c907351684bf044b600fe2354784ca8cbddc05d9219d1d5d55723"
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
