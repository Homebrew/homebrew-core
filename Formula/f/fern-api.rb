class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.252.5.tgz"
  sha256 "b957b1eddbedeef7b3b7fda248d43d222de87dd3d6dcdd24f2320656ce035516"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "056ef7c4a0d48f77eb3c46fc80824f97db366c0e01616fb7a5eea9df8723f66b"
    sha256 cellar: :any,                 arm64_golden_gate: "cc837203c46c97d1218191d2e2b4a85b3cb7f6901091bca83a62c6fdd3485f3f"
    sha256 cellar: :any,                 arm64_tahoe:       "cc837203c46c97d1218191d2e2b4a85b3cb7f6901091bca83a62c6fdd3485f3f"
    sha256 cellar: :any,                 arm64_sequoia:     "cc837203c46c97d1218191d2e2b4a85b3cb7f6901091bca83a62c6fdd3485f3f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7fc20fe966725aaa487689382e67f5090bc14f17bee5f16a27aa4b1adc6f13cb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "77536fd20131e6de92df90e92102dbfd09e0ecff89340eeab12dcace13cd18ec"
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
