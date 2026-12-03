class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.234.0.tgz"
  sha256 "6ca1e2be13b411c4e0728e9b79743d6919a2992694593aea51e4434727b154fa"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "89d111ea9ae4ce3ce094f4567ee5771a6873833815e4c474ff12d1f46984cc4a"
    sha256 cellar: :any,                 arm64_golden_gate: "99b0ade53ec9f040ea38b29e4fb7e1254050d63cc8d43099a91a14d10df43504"
    sha256 cellar: :any,                 arm64_tahoe:       "99b0ade53ec9f040ea38b29e4fb7e1254050d63cc8d43099a91a14d10df43504"
    sha256 cellar: :any,                 arm64_sequoia:     "99b0ade53ec9f040ea38b29e4fb7e1254050d63cc8d43099a91a14d10df43504"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4a6237c33e72f1db516b59d62c8d7fa7c4f7cb081cfca55278a1e0b7db0fc97"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7a1223b5f1e395ae43dc50218686d311155f849e39360d3ee6fb220f4de345ff"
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
