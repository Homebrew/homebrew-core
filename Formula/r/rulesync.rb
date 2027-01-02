class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-60.0.1.tgz"
  sha256 "f08068a8a3e2ffe31d3ffa5956c94c1019fa65fe3ac22c9e1134c3714238c36d"
  license "MIT"

  bottle do
    manifest_sha256 "c0730ff1a77b7b7c95ae7bed9e3acdb64c7903bd0575d8e639e93062f57ee064"
    sha256 cellar: :any_skip_relocation, all: "5c0c0ddb6bf39998cce20467ca0734a242a295ddbfff98ae62f7c79bb01ce4a9"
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
