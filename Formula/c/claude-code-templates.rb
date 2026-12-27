class ClaudeCodeTemplates < Formula
  desc "CLI tool for configuring and monitoring Claude Code"
  homepage "https://www.aitmpl.com/agents"
  url "https://registry.npmjs.org/claude-code-templates/-/claude-code-templates-1.35.0.tgz"
  sha256 "e5b7324d468025b0a318de257c31d938c5f1c6a53fdd658624b620a3b7251e73"
  license "MIT"

  bottle do
    manifest_sha256 "161eee1abae9d31e60d26aa51126a6539acae78cd0d16ebfbb861505bfb134fc"
    sha256 cellar: :any_skip_relocation, all: "b4e639937b3397e303e1ac7715c3f3f210a8a1a6b9b911b43c333d70b881c2c8"
  end

  depends_on "node"

  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove optional fsevents (for chokidar) to make an all bottle.
    # This was default when scripts were run due to `node-gyp rebuild` failing
    rm_r libexec/"lib/node_modules/claude-code-templates/node_modules/fsevents" if OS.mac?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claude-code-templates --version")

    output = shell_output("#{bin}/claude-code-templates --command testing/generate-tests --yes")
    assert_match "Installed 1 of 1", output
    assert_path_exists testpath/".claude/commands/generate-tests.md"
  end
end
