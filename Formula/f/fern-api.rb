class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.252.0.tgz"
  sha256 "0e344cbbf694d16638dc7f855931975da28511db0493e3a3355066e8c4f49d56"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c287389c5d81c2af6131c0599336427b017153c3b9da7acfc8b430874abb23a9"
    sha256 cellar: :any,                 arm64_golden_gate: "ca2009b91a6bdd6a8727d52f88137b6363a6a7ace1ec5032c33a357b1109d856"
    sha256 cellar: :any,                 arm64_tahoe:       "ca2009b91a6bdd6a8727d52f88137b6363a6a7ace1ec5032c33a357b1109d856"
    sha256 cellar: :any,                 arm64_sequoia:     "ca2009b91a6bdd6a8727d52f88137b6363a6a7ace1ec5032c33a357b1109d856"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b328304f67657088ab3e7cb8126fa8e7931752914099d26d2535b6f100f93e1d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2235cdea4168f4ac4612d1ec0bf67265770670ed5c1419d3cb7c79db892624bb"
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
