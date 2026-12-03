class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.3.583.tgz"
  sha256 "41e6e337b9812dc7949d68164b601d8032686cc00c6fc2df087b0dc1ae905ea6"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "6011e0592ec9b08195bfd46281e9ee31204a5d4c574dbefcade7e5cb14ec879e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2140c6f62f5935986444977cc2cdd12363a94e69e500bc872238f85e8424c5f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2140c6f62f5935986444977cc2cdd12363a94e69e500bc872238f85e8424c5f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2140c6f62f5935986444977cc2cdd12363a94e69e500bc872238f85e8424c5f3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "65703155476d6971d751aebfe9f5e3040f30bf2d7aeedc63bbb5ba6e07921690"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "493887903fa39f69621db84ba46bfc9d9a66e39f2c003456daaad7abe25fcb75"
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
