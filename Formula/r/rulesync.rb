class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-44.0.0.tgz"
  sha256 "467d12cb85bf665837520d1fb065e56eaf2e2a0eaf09883ad4722ce6c102d729"
  license "MIT"

  bottle do
    manifest_sha256 "433d554a329aee1280f975d57feef9d6ed0c460c8eb9cc65f0a2ba1658c41c26"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b59d7ace030f9f0aa97c67307fae9bfd5be1e66db327b8f2d5392e92882134b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d12e1343745e33b284b9f8c4ac3e696af7c29843a427cabeec7eb94764922fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b59d7ace030f9f0aa97c67307fae9bfd5be1e66db327b8f2d5392e92882134b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8117b162cca98a742cb4e0ae7d9f3e883ce374efa3cefd9099846f26b31ccbb3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8117b162cca98a742cb4e0ae7d9f3e883ce374efa3cefd9099846f26b31ccbb3"
  end

  depends_on "node"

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
