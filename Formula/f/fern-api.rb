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
    manifest_sha256 "56743fea7f9b55ea7542ddb267e9b8973889e950f80c879a8b9af9dd2b3a32f1"
    sha256 cellar: :any,                 arm64_golden_gate: "5b7e3e4ce41f0fc90e5aca4a814151337d989230259cd48a8106710a50c3dea2"
    sha256 cellar: :any,                 arm64_tahoe:       "5b7e3e4ce41f0fc90e5aca4a814151337d989230259cd48a8106710a50c3dea2"
    sha256 cellar: :any,                 arm64_sequoia:     "5b7e3e4ce41f0fc90e5aca4a814151337d989230259cd48a8106710a50c3dea2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fd7de49dd9e7af4523c71ef564c040e529b80ca6fb018335621620d5a25e353d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "81619b93e1261d56368751908450680dbfef23a14ce30488b80cc33f82858828"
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
