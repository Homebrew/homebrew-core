class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.231.1.tgz"
  sha256 "ba2b1adb0ed28116df8a03dcee7cb8f38db3964e5e2f7337f814fabbe69358b1"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ac4efd6b238f375ab5c783e7fe514ea101553260b91b54db5d5ce7ed187c7328"
    sha256 cellar: :any,                 arm64_golden_gate: "cf485a2450b661acb8e8fbc4f17694db94ef1045a2bb5c1cd5304b06ddb65864"
    sha256 cellar: :any,                 arm64_tahoe:       "cf485a2450b661acb8e8fbc4f17694db94ef1045a2bb5c1cd5304b06ddb65864"
    sha256 cellar: :any,                 arm64_sequoia:     "cf485a2450b661acb8e8fbc4f17694db94ef1045a2bb5c1cd5304b06ddb65864"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cbaf2d707e8e06d496f1b393f41747c030b3a368ddf8687b046fc1f387b0442c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c10b74858416a7c4d7b3671c512464f1afcb8de2ab80fe306dfd753daa596f93"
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
