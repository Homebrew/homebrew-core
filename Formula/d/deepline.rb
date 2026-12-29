class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.212.tgz"
  sha256 "6fe76be989b01e96cd9fa1fd4cd2c5b2af014beeace113b5ec0ef322a2e13727"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d0a6106275e6dfab82477e73802dd9b56df0a3157f44f10cec7cb99bbf93a320"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2a9f18e13106ca165d39153155165daa8f1565470e0a5aefd362c6374fec735"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d2a9f18e13106ca165d39153155165daa8f1565470e0a5aefd362c6374fec735"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d2a9f18e13106ca165d39153155165daa8f1565470e0a5aefd362c6374fec735"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d53cd1a703619f71ea685e0138fe70503b990a8de72182e577097c9c0fd4f4db"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b3a83f16af5df3bd0bb762d6726c5559ccb7902f0b5f08c059542e5b4c8e8a76"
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
