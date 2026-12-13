class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.4.tgz"
  sha256 "fcbc9f934f4d2362f2addaaae55dd22124a991a19215d3d378265ff9c9bb75eb"
  license "MIT"

  bottle do
    manifest_sha256 "d9fa13f793666ef0f6625072496effaf17329913148bede03890dfc29a56f431"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06621fba563d3d964b7b1e7e37c59b13fee8048625c1b72e9fa4a36dc2d4bcaf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9117ab4af139e7b882f1c2e638e58f68393340dd72cf86ca35bbca6fb827710c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57c4d5fcddf35a063a302fac44b723114320c91015f885cd6d5102beb3070326"
    sha256 cellar: :any,                 arm64_linux:       "cb9562ee9d1992276e2ac03f5f54b0c7bc379d246442182aa1a0acaaac965178"
    sha256 cellar: :any,                 x86_64_linux:      "408291cada68417c04fead7bd62e2be83505f9dd58a25c7295370f82a23570d3"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    cd libexec/"lib/node_modules/Haraka/node_modules/haraka-plugin-syslog" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haraka --version")

    system bin/"haraka", "--install", testpath/"config"
    assert_path_exists testpath/"config/README"

    output = shell_output("#{bin}/haraka --list")
    assert_match "plugins/auth", output
  end
end
