class Ktop < Formula
  desc "Top-like tool for your Kubernetes clusters"
  homepage "https://ktop.app/"
  url "https://github.com/vladimirvivien/ktop/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "be88427e8e568391bb3b57e908d15b28f73d2be1b50d5918d0fb73249feec944"
  license "Apache-2.0"
  head "https://github.com/vladimirvivien/ktop.git", branch: "main"

  bottle do
    manifest_sha256 "d040c517f9a6a0e54b724e9a6fdaed4f08fe295071fa273a1749dbee871495c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41ee2e399b49c63019db708b109406923d3145e522f9ee0e7fd53603c3ceb8fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69287e4727fbae9cabf4826a518883948f26f861ab5faacc3ed783aae7921b99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb9b92ae04507506f966d64c3e5f5078e646ac5b8e2b4aa9cdc14cde466592cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2d77253e639ee3549b3abb15f163b20838a84d3cc1fbafa265bfbe0a87b4ae8c"
    sha256 cellar: :any,                 x86_64_linux:      "cdace2821a22344c9f09532fa294542e4e66d4860d0af7322e148ebc850dae27"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/vladimirvivien/ktop/buildinfo.Version=#{version}
      -X github.com/vladimirvivien/ktop/buildinfo.GitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    output = shell_output("#{bin}/ktop --all-namespaces 2>&1", 3)
    assert_match "connection refused", output
  end
end
