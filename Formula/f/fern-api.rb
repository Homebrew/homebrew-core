class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.255.0.tgz"
  sha256 "fd2434844406769475091a15ab3abc72975d5dc44fe25d89496758ca9f0f2e82"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0f7679526b7200bf2d551c9f77ef55c9747413299ce0ee64410ae236e72b1c6a"
    sha256 cellar: :any,                 arm64_golden_gate: "1bed9654f1b5641d3198e2b5a7b1bea9940fbc05d98bfd2025c6683d8ea9e7a7"
    sha256 cellar: :any,                 arm64_tahoe:       "1bed9654f1b5641d3198e2b5a7b1bea9940fbc05d98bfd2025c6683d8ea9e7a7"
    sha256 cellar: :any,                 arm64_sequoia:     "1bed9654f1b5641d3198e2b5a7b1bea9940fbc05d98bfd2025c6683d8ea9e7a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d9b056f7e7b48400cd19ccc24c2cbfe82c6b9013446196beb6f51f43269e68f5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36a054db4a1dae5a7e4234850fc3736502788d2bd11078a4fd52b5acd379b605"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    # Supress self update notifications
    inreplace "cli.cjs", "await this.nudgeUpgradeIfAvailable()", "await 0"
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    system bin/"fern", "init", "--docs", "--org", "brewtest"
    assert_path_exists testpath/"fern/docs.yml"
    assert_match '"organization": "brewtest"', (testpath/"fern/fern.config.json").read

    system bin/"fern", "--version"
  end
end
