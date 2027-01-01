class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.242.tgz"
  sha256 "a62567fcb98e0f75466774e99aa04e4f2cd126ec5c73117b0bdab3e69d96ad68"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "02f40f669c550319446d43b4d143860a64a9af9bf61d02a2fd9cc8b1ccfd3598"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d5598211262183ad62d3444ac4ba7ac040d92d4bf3e9a1d158673027640dc56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d5598211262183ad62d3444ac4ba7ac040d92d4bf3e9a1d158673027640dc56"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6d5598211262183ad62d3444ac4ba7ac040d92d4bf3e9a1d158673027640dc56"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0add80b365120c749a3cf25198908552250faa70a67a9e9d71a4bee4e2472154"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7f58b47a0b408399a88ae279dedd1fdee2aa7a8699f9d42b9f13c70209150528"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
