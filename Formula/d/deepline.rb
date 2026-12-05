class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.16.tgz"
  sha256 "8c71f3b54bfd27540832adec35a361ae1557a0328f13b6cb14a62e09f7a2cf47"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "cbf7057484b956939e76be4de92a8916dbdbc03f89f0f0ddbd00a5dee7319ef5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e4d530e4ffe2298699b12aef97e49816574da6ca7455b3b9489c04b6eb5c2983"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e4d530e4ffe2298699b12aef97e49816574da6ca7455b3b9489c04b6eb5c2983"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4d530e4ffe2298699b12aef97e49816574da6ca7455b3b9489c04b6eb5c2983"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "494d380abc7c0a583945461f76e4cd01d775b5f045ef34c2f4b27f7f285e0b00"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ca2e77abf7b58386d6414254fa4f2bd874bc2696d78c7e80b48bdbebb085ddc1"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
