class Muffet < Formula
  desc "Fast website link checker in Go"
  homepage "https://github.com/raviqqe/muffet"
  url "https://github.com/raviqqe/muffet/archive/refs/tags/v2.11.12.tar.gz"
  sha256 "388f084689d4fa2aae1a9301bb2a4405bb5585b47a1292643027a26c801560f6"
  license "MIT"
  head "https://github.com/raviqqe/muffet.git", branch: "main"

  bottle do
    manifest_sha256 "d7b057a5bf19a2012a3b6775fa5cf3cdbc9b9a65f923ea43672770e9cdc4549c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f61062d0d9980fd8756d5b66048dbc3298edf3ec5c4699dfc9607e11f32ea048"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f61062d0d9980fd8756d5b66048dbc3298edf3ec5c4699dfc9607e11f32ea048"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f61062d0d9980fd8756d5b66048dbc3298edf3ec5c4699dfc9607e11f32ea048"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "297dc680b4aa55e4350c80530193dd3df45d2a73d2c72860be1528b201713514"
    sha256 cellar: :any,                 x86_64_linux:      "9d9bceedafe308506fd7aa84f243d5e21d3a80b0d6499ed0a806500d80347928"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/muffet --version")

    expected = "failed to fetch root page: lookup does.not.exist"
    assert_match expected, shell_output("#{bin}/muffet https://does.not.exist 2>&1", 1)
  end
end
