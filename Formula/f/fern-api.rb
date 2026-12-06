class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.241.0.tgz"
  sha256 "b332d7b9f0ca9b4ebfd43a5478c5ca6b161719f1be32c6c8ac286a933397d981"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "165c16816557b1307d48e02cfa907b6b592349ac51334dd353a752df4bb696c8"
    sha256 cellar: :any,                 arm64_golden_gate: "f8e6cb7ba0d5c180bf75ae7eae173bca4075970656a9d24958925bd937333c83"
    sha256 cellar: :any,                 arm64_tahoe:       "f8e6cb7ba0d5c180bf75ae7eae173bca4075970656a9d24958925bd937333c83"
    sha256 cellar: :any,                 arm64_sequoia:     "f8e6cb7ba0d5c180bf75ae7eae173bca4075970656a9d24958925bd937333c83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "92201a0960dfa6844e0560cf618381aada68c3d67697b30bc31877f1f2dcd8cd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c19a2c6f560beef66f07a685e62f737f9b23e2d3e5b1c2f946a7f38bfa169df0"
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
