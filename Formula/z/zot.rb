class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.3.tar.gz"
  sha256 "f95de08e666224e36b585140b2cc3d9f456f6c5806c9366f419998325d621dfe"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "ebe6651f290b7981946a49fbfe473de6c87b2a868cfb62af3b951c3f2a06de1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6b9483e664f267a84513281850551e8b33f5b3560fb2c3849989a129f56e314"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6b9483e664f267a84513281850551e8b33f5b3560fb2c3849989a129f56e314"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6b9483e664f267a84513281850551e8b33f5b3560fb2c3849989a129f56e314"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "caef08c4be11c9afd5ec665864e3048227e557443a880fea2bda364765895efa"
    sha256 cellar: :any,                 x86_64_linux:      "905041d8b3aeb89f259df9f78e2e942af24b46736594ec5a96e2f263250f9b37"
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
