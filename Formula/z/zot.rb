class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.96.tar.gz"
  sha256 "7eeceeadb1d7cac27f74b95ede000a0e3bb8c94974ffc9a3a0ad9f452e8ad1e8"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "b1157dcad7399157843ab5db476e1e8659b5d75ff3393ca7e6b5f608449f6ecf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8305fd2cf287a70fb6e8a4cded3bd75e9222de0b1a68d4a2b96def630dd41dcf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8305fd2cf287a70fb6e8a4cded3bd75e9222de0b1a68d4a2b96def630dd41dcf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8305fd2cf287a70fb6e8a4cded3bd75e9222de0b1a68d4a2b96def630dd41dcf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "13ac3279a53fb3534ab0e9837bc4e88fc7c009a39bdb865a983487d31ec45104"
    sha256 cellar: :any,                 x86_64_linux:      "95f71ccaade164014adbe6e68153166d088027c2d63a3496442cb5c082537868"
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
