class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.239.1.tgz"
  sha256 "b43ef0e08b957a2c30e02ee0aa64d482e7b3407a43ccfb34c0b21e3cfb697a4d"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "972d55e4672c88c0ed809e2a93d9d9db1b9b49143635a9de08c441db1b823478"
    sha256 cellar: :any,                 arm64_golden_gate: "ea208272455d828494774d1851c6ae781eb0d32fb747fc4cc8426aa09ad9d7de"
    sha256 cellar: :any,                 arm64_tahoe:       "ea208272455d828494774d1851c6ae781eb0d32fb747fc4cc8426aa09ad9d7de"
    sha256 cellar: :any,                 arm64_sequoia:     "ea208272455d828494774d1851c6ae781eb0d32fb747fc4cc8426aa09ad9d7de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "67ee503cfcf9cf2694124915c4ec4de03a86c573a878abcb9f9ba508c7188fca"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "300d16803b626ab33137ed791ebd6da8659989dc6a2586e795bb07c182f77e1d"
  end

  depends_on "node"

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
