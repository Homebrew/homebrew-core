class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "0629f1c8a57a3bae210435fc73657d6f17e7ee33db94fd48680f5ec67a20f05b"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "815697544ce57d5c19ae8b635704b2c63b0cfc0c85bd73e548a439b0b4bf5492"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba12509d12493cfaceacb46fe88e261f315fe4dde1731c3e140d33dd7d982c84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba12509d12493cfaceacb46fe88e261f315fe4dde1731c3e140d33dd7d982c84"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba12509d12493cfaceacb46fe88e261f315fe4dde1731c3e140d33dd7d982c84"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ead94852a87fca2905547d3f8cdb22ff10ff39f18bc07f581f3e2d24694570db"
    sha256 cellar: :any,                 x86_64_linux:      "9cfc6e672799ec943a6f2faf4b2c70b8ffb29f24a9ba34c758e7ccc06055ef6e"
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
