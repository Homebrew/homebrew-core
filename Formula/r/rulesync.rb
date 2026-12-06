class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.20.1.tgz"
  sha256 "818aa2f19072433161440b7d30e727e6fcc212465555f23aedbe2e678a669b9b"
  license "MIT"

  bottle do
    manifest_sha256 "796e1dcaf46fd640430621c5cbc9adc8054b88cdfbc92a518e1dec5ce5e485ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e38e6a31b5eaa4d887af7fa4225d19675f18904508c1b1246ac76b341aaba54c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e38e6a31b5eaa4d887af7fa4225d19675f18904508c1b1246ac76b341aaba54c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cacbf4e5b8b7c44e23f48cbddc799aea8389876233b0342793a37118f3158c32"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b9921bc2b7bd6ff7b70ba1fe4aeac0d0c3d37d413e85662c7b7eea4f77881313"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b9921bc2b7bd6ff7b70ba1fe4aeac0d0c3d37d413e85662c7b7eea4f77881313"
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
