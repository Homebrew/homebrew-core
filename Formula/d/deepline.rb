class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.181.tgz"
  sha256 "04cb20299e746034f44aa1f18360b2afe780022f1a9ab94c98de39d1b2028ce2"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "8ed9af17cbbb19fb7d5ccf7cc397cbc4a36ba2c1f16754d29fc646e97620cba3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c46a39aeb989e2dfc97cfe22063076801afc58ac2d18f1057c41fb2d38ce2e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c46a39aeb989e2dfc97cfe22063076801afc58ac2d18f1057c41fb2d38ce2e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c46a39aeb989e2dfc97cfe22063076801afc58ac2d18f1057c41fb2d38ce2e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b89491dceb9bb6224ccce122aae9c6a24cccdeae37532683d443b3cd1c26b672"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3e21df1716c64aeffce2065eb9b791f27653e213223491de7de6cdadb00bfafa"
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
