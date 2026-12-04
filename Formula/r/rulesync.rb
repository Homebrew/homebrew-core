class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.19.0.tgz"
  sha256 "c9580ac2e4b394fe96683041a7bae2fc157794722a1ecfbe9cf5c08b203910c1"
  license "MIT"

  bottle do
    manifest_sha256 "344ec298bd0918972dc8f9d3d9734a6e6d3a50c1653573e445577d65648f86b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "98d7f694a9f965dd16efab4d1cd7ec5554a9cc09384b1f50ae2c44f83fc0bafe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98d7f694a9f965dd16efab4d1cd7ec5554a9cc09384b1f50ae2c44f83fc0bafe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "98d7f694a9f965dd16efab4d1cd7ec5554a9cc09384b1f50ae2c44f83fc0bafe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e99cef3ef42895a8f494f5b991cd251b490ab596cd2c91bd0c9d68af3b53469b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e99cef3ef42895a8f494f5b991cd251b490ab596cd2c91bd0c9d68af3b53469b"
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
