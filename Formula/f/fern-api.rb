class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.257.0.tgz"
  sha256 "97b6a76d05bb9c8b7ae2d2063c8987e2d356dfcaa9d0f4b54f1c78ce220879d4"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "24465659da504f7d65979f39f65d30ad670b88b3f773b186e4c7e7396ddbfa0f"
    sha256 cellar: :any,                 arm64_golden_gate: "cbb0eca0c7e1bd6fe39efbdb417549d904f538b84422a76e8c3087760b3eb356"
    sha256 cellar: :any,                 arm64_tahoe:       "cbb0eca0c7e1bd6fe39efbdb417549d904f538b84422a76e8c3087760b3eb356"
    sha256 cellar: :any,                 arm64_sequoia:     "cbb0eca0c7e1bd6fe39efbdb417549d904f538b84422a76e8c3087760b3eb356"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "495ee446d97c515b6224c161346f83a089bb4e5f939773faf81b0dc19c08cf8a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4ff81e5780840b291f1af69e8af095e470625a256dd9034195e6c97179e2cb60"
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
