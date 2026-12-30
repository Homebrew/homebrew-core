class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.15.tar.gz"
  sha256 "177576ecaece75e07af42ecb6fb8a33f6f7f9afbdc86241cc1e151de71efdd77"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "e869138996fb851f2df242c6a9dbedac39c46967ed4d6b5452dae29db879350f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eae90f6f139cba355346215204293e9d8b869668a6700450d2e284abe051882b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eae90f6f139cba355346215204293e9d8b869668a6700450d2e284abe051882b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eae90f6f139cba355346215204293e9d8b869668a6700450d2e284abe051882b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebc99934d3b2fb63edcd7484738cbd1903853795cf2c735ccedc8a632c019c96"
    sha256 cellar: :any,                 x86_64_linux:      "5e6221598b565bfddbed678a6fbeb7e81fdaf6fb65f11b1f30e5ae97471c8a59"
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
