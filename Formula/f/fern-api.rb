class FernApi < Formula
  desc "Stripe-level SDKs and Docs for your API"
  homepage "https://buildwithfern.com/"
  url "https://registry.npmjs.org/fern-api/-/fern-api-5.258.0.tgz"
  sha256 "87706795bfa596511679738261fa5d4689e2514ef5aac07fbc9dacccf878499c"
  license "Apache-2.0"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "986ccf29d6acc8e3113e1334b4887372d880761d290801443f9b7b040dda0ca1"
    sha256 cellar: :any,                 arm64_golden_gate: "e0d58652ff18270a9dbffddc0cca67361feb49e20439789de6318d7f10425e55"
    sha256 cellar: :any,                 arm64_tahoe:       "e0d58652ff18270a9dbffddc0cca67361feb49e20439789de6318d7f10425e55"
    sha256 cellar: :any,                 arm64_sequoia:     "e0d58652ff18270a9dbffddc0cca67361feb49e20439789de6318d7f10425e55"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1739de601d6f390f038f0dc4c6072530c81612d4d73e7770b7f9dea8778aaaa9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fa5f6dd625d8dfccf20abc6f344da5ff769820ca7162d54c513929827fe1a9e9"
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
