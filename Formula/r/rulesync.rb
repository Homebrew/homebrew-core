class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-58.0.0.tgz"
  sha256 "5dabd064b3fa3cb4ab0469b711a3f9de6f802531a1e08284d50acf61eebdc52d"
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
