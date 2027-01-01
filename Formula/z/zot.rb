class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.16.tar.gz"
  sha256 "596c51399031de95e041c0598d58b9643e7a08f7924408b05ec0e84147c877f4"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "303c601e0106dc1dbb57e18f91b6fd361463229819f3ff4ac84bb7acb11ba53b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4b223702ac91d389410aea575fa3fb4be59f87786cf42dbf5c6abee5aabc3ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4b223702ac91d389410aea575fa3fb4be59f87786cf42dbf5c6abee5aabc3ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4b223702ac91d389410aea575fa3fb4be59f87786cf42dbf5c6abee5aabc3ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e4a0799bca527a46cdc43b102f3f892b93a5b451c0f6996434f341dc6363b137"
    sha256 cellar: :any,                 x86_64_linux:      "f0abad54b008fbccee8fd3061ca4f51b8c4aa95b09fb5cca01bf068982bb2282"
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
