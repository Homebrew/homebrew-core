class ClaudeCodeTemplates < Formula
  desc "CLI tool for configuring and monitoring Claude Code"
  homepage "https://www.aitmpl.com/agents"
  url "https://registry.npmjs.org/claude-code-templates/-/claude-code-templates-1.34.3.tgz"
  sha256 "cc0b615cfc7632c77ed7315c192a71a327d8219f864eef6786d94ee711b6ceb2"
  license "MIT"

  bottle do
    manifest_sha256 "a14dc937679653ecd042e91333578fe872de266a06a3af69103a10eb72c1470b"
    sha256 cellar: :any_skip_relocation, all: "deab64fc5fe5885970924dc972777abcc018b38fc3925e31e104285952f0fb5e"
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
