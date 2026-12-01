class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.94.tar.gz"
  sha256 "eacbc74ecb45e9f99eac6ad6f114487854a8441189b5879e7ecc957662b79cc4"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "bec2fdf34a3552d5383d114c3745289456e4f9e4164eba8c65ff7bf329a0698a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eede9b37b95d2540dd080a64c489f74b0b3f6fd5228c730577561661ff6a5fa4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eede9b37b95d2540dd080a64c489f74b0b3f6fd5228c730577561661ff6a5fa4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eede9b37b95d2540dd080a64c489f74b0b3f6fd5228c730577561661ff6a5fa4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c65f38f6599b48ce784ed4c10318814981d4870bf2504465d72a36bc9c540bb3"
    sha256 cellar: :any,                 x86_64_linux:      "e0e857d8d3f25c0ff9785933e2c62dde1cfe5805992db6be182111f57596f56e"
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
