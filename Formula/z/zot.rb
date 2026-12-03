class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.98.tar.gz"
  sha256 "7bb36c7e491a71c6088f67115ebebb0d9eb5343c12fb67e4652abaff7b50cb75"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "4fb9685da14801a9c9c50886522d216c33d9cf8762aecb26ab3ab285f1ddbe95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bfdc05c0dfe4d4381511a3c0797a29bd422e43fbe94b48e8015bd94b3f2c23f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bfdc05c0dfe4d4381511a3c0797a29bd422e43fbe94b48e8015bd94b3f2c23f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5bfdc05c0dfe4d4381511a3c0797a29bd422e43fbe94b48e8015bd94b3f2c23f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f1507cd141f450afed709af0d0d5cb283f97ffc4cfe10bd06870f0ff23513728"
    sha256 cellar: :any,                 x86_64_linux:      "35cddf091da83e7b7f6b6dd0c463f00c0b99c5c471b77feca0e6c74a0dd0970b"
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
