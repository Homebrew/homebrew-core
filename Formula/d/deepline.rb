class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.118.tgz"
  sha256 "00bda7259483d5b1536035ac875f4b07897724c5829a33dbc530d11cab8d50da"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5f5b2b534507f3b3ccbaea2699aead29f173de82dba447633e62d3fe5e02db79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "995497d4e6f26a3dc90e3039eb139ad019e6337350c85c80d7608cfc52d25c8a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "995497d4e6f26a3dc90e3039eb139ad019e6337350c85c80d7608cfc52d25c8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "995497d4e6f26a3dc90e3039eb139ad019e6337350c85c80d7608cfc52d25c8a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "86822a6beeaa4327e037401964be75a7d168462c3bf296afb12dedf9829f447e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0f055b428e9ca925a9e104ee23275ceda1ecfb8624cfef48e946b21bec6a49fe"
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
