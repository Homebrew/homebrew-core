class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-59.0.0.tgz"
  sha256 "576e23f04b44b9fae7e2e169e94df48e5022b756e0025769368e2509c1bd214a"
  license "MIT"

  bottle do
    manifest_sha256 "26fad4faa065fc25fcbfd6e717cc9fa367e1c744cf6292d7401c7543249c2382"
    sha256 cellar: :any_skip_relocation, all: "f8ea1feac08d380d1e58bd7dafe00fff4e46a600a46472411493b83b6da9339b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
