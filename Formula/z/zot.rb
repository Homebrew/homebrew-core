class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.10.tar.gz"
  sha256 "004418e81dd4a08f29963eb61c5868adebf8c2a2c7bcdcb3ae6698cc0a8e0c57"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "dee3d4c93184ba674b4cc2c33439057365338e27dd2fc884f8af2dd144a5c74f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe6ed1e7ea43b30b35a018e73e73eada19f3e9f29e5f8a108563d79f882594e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe6ed1e7ea43b30b35a018e73e73eada19f3e9f29e5f8a108563d79f882594e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe6ed1e7ea43b30b35a018e73e73eada19f3e9f29e5f8a108563d79f882594e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6defa72fd93ccc27d0070762a6a37b803606e23724dbcdf5d71630bf6191d8d8"
    sha256 cellar: :any,                 x86_64_linux:      "ea221929c33bfc2a9d32301a37a9b6f026f6611f6d81c50c90d2a929227ea605"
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
