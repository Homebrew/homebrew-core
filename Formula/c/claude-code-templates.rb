class ClaudeCodeTemplates < Formula
  desc "CLI tool for configuring and monitoring Claude Code"
  homepage "https://www.aitmpl.com/agents"
  url "https://registry.npmjs.org/claude-code-templates/-/claude-code-templates-1.34.2.tgz"
  sha256 "e56f26b0fd72dde2854087b3ea20b1173fd93fb52a47f0a8f0531bf2a0cb071f"
  license "MIT"

  bottle do
    manifest_sha256 "e9609b7eb742b82ddf213b6151a60126f2dd660567a1967fd6b53efffc1cb68d"
    sha256 cellar: :any_skip_relocation, all: "a16d784314ae826d1c7384c2aff651ba16ebc733c67715fed1f7b5c1eede1061"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args(ignore_scripts: false)
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claude-code-templates --version")

    output = shell_output("#{bin}/claude-code-templates --command testing/generate-tests --yes")
    assert_match "Installed 1 of 1", output
    assert_path_exists testpath/".claude/commands/generate-tests.md"
  end
end
