class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.245.1.tgz"
  sha256 "896d67830009d310c84e70944cb82e82b240f2805e383bb9bf3faf9e3dfa2e53"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c1766faba2c7a85996af6a342b29c08f6d018061048df611c1106db811583871"
    sha256 cellar: :any,                 arm64_golden_gate: "90417262f0e7f02d3a007505eddd5c99721fc0ae517ce95ed89cd456559481ce"
    sha256 cellar: :any,                 arm64_tahoe:       "90417262f0e7f02d3a007505eddd5c99721fc0ae517ce95ed89cd456559481ce"
    sha256 cellar: :any,                 arm64_sequoia:     "90417262f0e7f02d3a007505eddd5c99721fc0ae517ce95ed89cd456559481ce"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "94667fa4fc292a4676970104b3760a68b70fca6472c560e9fd92a13c4c00c776"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7e9014d500204dccfd608a158fd2828edfd29627aaf465ec5a1a2e2cd203ebdd"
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
