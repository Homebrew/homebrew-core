class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.124.tgz"
  sha256 "acaf91f15cc9bc5f479b2c24f85474ccbb813a060df83422b62b3b6483621b79"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d9eae7c67b3e9aa3ee71eff14de1a2cd83c0d485e6e700ec9532b839e196b253"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a91f447658306e824493678054d87737210f41dd6f8864abf715cfed47afbc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a91f447658306e824493678054d87737210f41dd6f8864abf715cfed47afbc6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a91f447658306e824493678054d87737210f41dd6f8864abf715cfed47afbc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e2166ad18de21bd4bfd1abf45c85b00fd39f0fb093b78f1ae7a3c08e773c5ac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "417ce02af60b1e8ac1fb37935590e901600203ba2ea00bd8cda3bc6ccb084429"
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
