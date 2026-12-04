class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.238.1.tgz"
  sha256 "d8977dcbeca1c650cf2163dead5feeb231fddf8b1f981b04ce8e3e3e9f4b7f0b"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "aaac415edfffc022346b3dbfce0f7702889aae1acfb6ce671273b384523fdf8d"
    sha256 cellar: :any,                 arm64_golden_gate: "dd9be6767672e3616a08f5e4a93addf99ac1889540c13c5bdc41f131a31c0bfa"
    sha256 cellar: :any,                 arm64_tahoe:       "dd9be6767672e3616a08f5e4a93addf99ac1889540c13c5bdc41f131a31c0bfa"
    sha256 cellar: :any,                 arm64_sequoia:     "dd9be6767672e3616a08f5e4a93addf99ac1889540c13c5bdc41f131a31c0bfa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "073ef79eb16e06376bc0ea79f7a94b29042197009ff7ddadc87386b0da81f825"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "88151e2016b84818c9a6f8eb153b7f78a7d1e545931178618b7220a89b15a07e"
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
