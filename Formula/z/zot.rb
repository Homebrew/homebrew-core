class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.93.tar.gz"
  sha256 "6d721709605787af0c5ffa59bdec15519518d50dfae5199d84ef9668c5897703"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "284783789390241d78090b398d0b006f873873b052c173b837ad04b840b26395"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78993c7e3dfaef2fdbd0be28f8a6d812de501628dc3583387f978536ce9fe6f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "78993c7e3dfaef2fdbd0be28f8a6d812de501628dc3583387f978536ce9fe6f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78993c7e3dfaef2fdbd0be28f8a6d812de501628dc3583387f978536ce9fe6f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9e707d6627bfad266c2e8548d4ce219a83f63355a30b942a60b2d292003bb051"
    sha256 cellar: :any,                 x86_64_linux:      "69c09d2d9dbf3616ce1c22f829dd810d1383ec37c9051032aba720dcedbfcb44"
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
