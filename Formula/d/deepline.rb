class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.102.tgz"
  sha256 "1bbb2492553d2d2d36b822b89ba3e59e0fa806d5ba39a6f6169703d79f6ffb4c"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2a75303d8ad7fb035249b2d4a3fd027268d85a9ac09e412bd94eb04dd217d069"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f17660aa0420ac1554bdc9e7d5047930f1a81a22c523e18a04fc1bc8d6079b5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f17660aa0420ac1554bdc9e7d5047930f1a81a22c523e18a04fc1bc8d6079b5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f17660aa0420ac1554bdc9e7d5047930f1a81a22c523e18a04fc1bc8d6079b5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e0182eca414e397cb4cfc8f14b11cbab5c4004eeb9d9f720ad83b5cc50d9654"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "71833eef86ab7d00f44a57d10a2d51a688e700e08ee3b5344b0e47c6c285af92"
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
