class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.17.0.tgz"
  sha256 "56e6db4e1d094e08d9008469537075fca124bbe3972597798fffebe97ec998b2"
  license "MIT"

  bottle do
    manifest_sha256 "eea0a9236879be38e4985b278b423130348e388c2682a62c43dfc83677448c20"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b357819ef9fe624127e8bfbfc121782da41be3c65c282066e6f74eb01142c0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b357819ef9fe624127e8bfbfc121782da41be3c65c282066e6f74eb01142c0f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b357819ef9fe624127e8bfbfc121782da41be3c65c282066e6f74eb01142c0f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "563a80d4ec02fde9755702089d2abaea51bc65d49018c3c891bd3c4200686081"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "563a80d4ec02fde9755702089d2abaea51bc65d49018c3c891bd3c4200686081"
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
