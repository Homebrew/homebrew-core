class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-51.0.0.tgz"
  sha256 "e1769193d3b66b86222fd394164507e09265fff856f76a6158258f8bcf78b717"
  license "MIT"

  bottle do
    manifest_sha256 "6023e120d42930d3fa54dc1f499dba6fe82e03eb8639f15175146118999aa934"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03fec9bf3e6b38cb98ad1c2e95ace4ebc9ea750439993ca2e7a7285ff92b3794"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03fec9bf3e6b38cb98ad1c2e95ace4ebc9ea750439993ca2e7a7285ff92b3794"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03fec9bf3e6b38cb98ad1c2e95ace4ebc9ea750439993ca2e7a7285ff92b3794"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "205b588e48ad658cc38e8957a53a125964e3ec9225d6c52cfeafa213f2cb48cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "205b588e48ad658cc38e8957a53a125964e3ec9225d6c52cfeafa213f2cb48cc"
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
