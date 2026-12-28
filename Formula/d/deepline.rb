class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.198.tgz"
  sha256 "62f8d798884b898645414c51632fa6c8a1bc61410917e2aa14dc603526deec65"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fed70584d4c5689a1db77c54991fa5f62148b217b16fb451feb72727ead7f9fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "171d76b7baf1aad070b1f786a86bf43bbbae9e93ac7d9aeee9ae03030f7799ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "171d76b7baf1aad070b1f786a86bf43bbbae9e93ac7d9aeee9ae03030f7799ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "171d76b7baf1aad070b1f786a86bf43bbbae9e93ac7d9aeee9ae03030f7799ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9bbc6c068b0b43344fda18ff6fc9b11b74caa4bc106366648dad4dcb1aa8dd58"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b249007fd8cd2cd4f42bc971ac2dfc5de7edceae5e9b016897e1aa844004aed3"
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
