class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.258.1.tgz"
  sha256 "1b63b4f1d59dafddeb455893c6148a1da836cf4f2e1009541fd1bc62dfa8968c"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5b068a042624ef83d1cbfbbf348d6e0674d1ba5d5e7fe467d13a0eb34426b92e"
    sha256 cellar: :any,                 arm64_golden_gate: "ad63787a1c297add5e331b5e63ec2a5628e3fcf05df82e8b38716b4a48f02689"
    sha256 cellar: :any,                 arm64_tahoe:       "ad63787a1c297add5e331b5e63ec2a5628e3fcf05df82e8b38716b4a48f02689"
    sha256 cellar: :any,                 arm64_sequoia:     "ad63787a1c297add5e331b5e63ec2a5628e3fcf05df82e8b38716b4a48f02689"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "02ce23d44fb671a939598191b70c00cc2b8e29f4e3cac404e9d25caf47be6056"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "622df8e389eb1d5c575686c151a5bea2bd9c5c0a5751446e9847a12f2e3c6a57"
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
