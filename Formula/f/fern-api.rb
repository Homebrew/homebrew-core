class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.250.0.tgz"
  sha256 "9ed172edfbe742175bf9c372db9c06b5f77f498b87733757d07518ce3b8bf101"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "34bd11f02c833978126fa48aa210bd6c37b88afddf596fccef26bf22342c3d63"
    sha256 cellar: :any,                 arm64_golden_gate: "b5b9e967567be5e6905be4a931cce9bdf9b97730ff7ea6577e81fa3b873f72eb"
    sha256 cellar: :any,                 arm64_tahoe:       "b5b9e967567be5e6905be4a931cce9bdf9b97730ff7ea6577e81fa3b873f72eb"
    sha256 cellar: :any,                 arm64_sequoia:     "b5b9e967567be5e6905be4a931cce9bdf9b97730ff7ea6577e81fa3b873f72eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9ed3256f173ecd37d151f15fbc9f6b62133974d97fa9a59bab53ad312fed5c19"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "880e1a2ea7f1bbd7df1603ae79b20cb84f32630406b675b4e9c630400489b636"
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
