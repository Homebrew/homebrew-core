class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.47.tgz"
  sha256 "da4b494ef05e81e536fc9666588ca34363998f31ac85bd2165fb2956f77c0614"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ba08671732c359c2be645214ba2aa46e2c57a27c3aa16a3b46113970fb64c112"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bddac58f8a8e1b5fa31002e5a4f25596d2b06b3f7290339f39eb8f1de84b6f5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bddac58f8a8e1b5fa31002e5a4f25596d2b06b3f7290339f39eb8f1de84b6f5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bddac58f8a8e1b5fa31002e5a4f25596d2b06b3f7290339f39eb8f1de84b6f5d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "91cd7ff2c7f332faf9135cbe5cb5aab4c750a6545676782958ea561c07cda7ee"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "582a12a02992c6e35f747f2f13eec08629f8b1c38d97db9190856b0c38dfdd49"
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
