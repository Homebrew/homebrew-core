class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "a50cd96c30d603c905424b1a3593fe6a1e43e68a2ea401533fd2343b6276beaa"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "df60f9824325c702933bd4be5638a7e7f9bffdc5d29fac83b634d0be01d6945d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6480b774ab5bda2fe0c3ac501a5fd9855e9bcee8e7913c0c7761518392f8a53"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6480b774ab5bda2fe0c3ac501a5fd9855e9bcee8e7913c0c7761518392f8a53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6480b774ab5bda2fe0c3ac501a5fd9855e9bcee8e7913c0c7761518392f8a53"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "465de98287c0f22c6398f1107242504b96905d395e2752cb11a50194cd299655"
    sha256 cellar: :any,                 x86_64_linux:      "10b37d22f4269ac41904d97a4b6a7f6f9e7bd0f1673fc49af52ecd059fca3150"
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
