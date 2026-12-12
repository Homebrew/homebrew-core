class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.247.2.tgz"
  sha256 "3aaeb35b25dd97503d92276d21dd6a7f8535ded4dea2a329264ff7c792258c61"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "57747b6526ae7305fe9d158a21f6dc32a5c8e36c7498e5f5c7a58901e2f16d6c"
    sha256 cellar: :any,                 arm64_golden_gate: "dff8a47bede1bb4be57b86ae73ff8a88bb68aac17cf5402ebae1f8c7d08516bc"
    sha256 cellar: :any,                 arm64_tahoe:       "dff8a47bede1bb4be57b86ae73ff8a88bb68aac17cf5402ebae1f8c7d08516bc"
    sha256 cellar: :any,                 arm64_sequoia:     "dff8a47bede1bb4be57b86ae73ff8a88bb68aac17cf5402ebae1f8c7d08516bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f4dcf78b76aa5c4498d90fa4be094dc2dd10bfdb7911c04dd83784c29f221f3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8a4b760b9125f94051de68f30bb3c9aef043c121158a97b6090821741389fbc3"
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
