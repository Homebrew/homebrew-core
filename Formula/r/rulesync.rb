class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-43.18.2.tgz"
  sha256 "2740180b2f433a8630e15f7019d5ea06084b1bc04c63bfb4240eb8d65797add8"
  license "MIT"

  bottle do
    manifest_sha256 "68255d1d3f60f5680fce1515a413e7563296b3389afb00d64942c1b9a31dab8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93fc38659c040cb08877f9317dc8d9a2ce9c97bbe2838c7f5c3448328ecfb45e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93fc38659c040cb08877f9317dc8d9a2ce9c97bbe2838c7f5c3448328ecfb45e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93fc38659c040cb08877f9317dc8d9a2ce9c97bbe2838c7f5c3448328ecfb45e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ed5b0c7d433744ea9155ed1cf542c9505ca8d47095df5fa8719e23627ce6464"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8ed5b0c7d433744ea9155ed1cf542c9505ca8d47095df5fa8719e23627ce6464"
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
