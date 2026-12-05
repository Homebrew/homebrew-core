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
    manifest_sha256 "6cd33455f830c75c4abeb5c5591053ce0eccb36e3af7fc04af7b698c5fa7436e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "58d0f1c51bfa5575ae897ba84ee926ed6250108bc78c98e8a230e53ba81ae327"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58d0f1c51bfa5575ae897ba84ee926ed6250108bc78c98e8a230e53ba81ae327"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58d0f1c51bfa5575ae897ba84ee926ed6250108bc78c98e8a230e53ba81ae327"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d671fe1d5d3582ce1d29e94dc0d07bcf9eb45b9300a4632abd75db6195e4b8ab"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bb238e2d3f7596b550159d77265b2aecd479227526b3088a2578abdac1f6b2d9"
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
