class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.254.0.tgz"
  sha256 "6fbba7fbc29c4db50a338c2e4451697f41e6e732597e5e5cb83ae8672657774a"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b77a0341d1e346ab2c89a0f324836e50684d4b0f275e6819066eb8200df41cf0"
    sha256 cellar: :any,                 arm64_golden_gate: "f74e16e82f6121ee34c8e14c4fa70df604b5265b0350ffea82256544143e7c7b"
    sha256 cellar: :any,                 arm64_tahoe:       "f74e16e82f6121ee34c8e14c4fa70df604b5265b0350ffea82256544143e7c7b"
    sha256 cellar: :any,                 arm64_sequoia:     "f74e16e82f6121ee34c8e14c4fa70df604b5265b0350ffea82256544143e7c7b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0183a4582665f1bc0ab82226f81e1baa8ece5c8fb79b612079e079541d80a3cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0b8102c66e94287393f1360ed56e2ac3680b20b120f96234c007318580b9e9db"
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
