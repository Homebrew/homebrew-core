class ClaudeCodeTemplates < Formula
  desc "CLI tool for configuring and monitoring Claude Code"
  homepage "https://www.aitmpl.com/agents"
  url "https://registry.npmjs.org/claude-code-templates/-/claude-code-templates-1.35.3.tgz"
  sha256 "5abb920a158ac0bc4d3cd532d9a91f3244ac676c34f7aa92564872a8bcbc3985"
  license "MIT"

  bottle do
    manifest_sha256 "262969829b5850e778d20c175c1b87e6bddbe2cb2d610a7028cb49c0c7b8abb3"
    sha256 cellar: :any_skip_relocation, all: "180c20e179115cd9d2beaabefe02a127bfcd1a624c9d53c4b7206ed23be27f15"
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
