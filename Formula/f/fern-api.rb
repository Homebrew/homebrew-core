class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.242.0.tgz"
  sha256 "8ef759291e68d5c617905f05336fc0c201363d5228a27d7b85c6cb828e45b04b"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "404bc69bd42a85ac602104bb03e8d9c1039cfa8f9b91e29409addbf204e79977"
    sha256 cellar: :any,                 arm64_golden_gate: "3116028b7a58753457ca05e0e6fc95b357e84c4e2f8861da9d7e85cd424999c0"
    sha256 cellar: :any,                 arm64_tahoe:       "3116028b7a58753457ca05e0e6fc95b357e84c4e2f8861da9d7e85cd424999c0"
    sha256 cellar: :any,                 arm64_sequoia:     "3116028b7a58753457ca05e0e6fc95b357e84c4e2f8861da9d7e85cd424999c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b8d63d4e7314d3bee25f9ecd4232a33152244a477ee7ea63d15c66dd128d8b6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "44bc5764252a72f0010cf35f2462a3c53a169babf91a0723c8b25dbc3f14f94a"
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
