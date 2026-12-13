class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.249.0.tgz"
  sha256 "d1560113b4332096432ffb709a14d2aac3486973b57832c142aad89a5be5b6e5"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7bde924f64d89946cdf27652a4d16d9cdb3697344e9f97aa085909189186bfa1"
    sha256 cellar: :any,                 arm64_golden_gate: "8849538441ad81ccc062d3ecec7a5b85ff2c495db01691cb4f2fe2dce18b43e1"
    sha256 cellar: :any,                 arm64_tahoe:       "8849538441ad81ccc062d3ecec7a5b85ff2c495db01691cb4f2fe2dce18b43e1"
    sha256 cellar: :any,                 arm64_sequoia:     "8849538441ad81ccc062d3ecec7a5b85ff2c495db01691cb4f2fe2dce18b43e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7173143ee009ca3053cac5a9c31d2fd0d8b38b30f7487833f15b338ad45f379"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "59d1f6fd969d8cebc5d259f12b51728905e67e694f02935b10c26f6b907a2de4"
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
