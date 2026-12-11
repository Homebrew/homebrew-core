class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.25.0.tar.gz"
  sha256 "437280efb0bc2c6aa4917957366f1d886beff7f5286add3d98b540c9b8b16264"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "74e98ef1a2a8284af37633d6a70a95e3fed356419b910dd6cc4d148d5d70e2c6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c5c53fa748de7b14ecae24c96d4b89df40d9c4881618cb634594c5b91f3f9e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c5c53fa748de7b14ecae24c96d4b89df40d9c4881618cb634594c5b91f3f9e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c5c53fa748de7b14ecae24c96d4b89df40d9c4881618cb634594c5b91f3f9e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2073580915e45e608a3a91bbd24cf6bb73f48545655b8f32519d2815f8458835"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2073580915e45e608a3a91bbd24cf6bb73f48545655b8f32519d2815f8458835"
  end

  uses_from_macos "jq", since: :sequoia
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    libexec.install ".claude-plugin", "data", "hooks", "scripts", "skills", "templates", "types"
    (libexec/"INSTALL_METHOD").write "homebrew\n"
    bin.write_exec_script libexec/"scripts/claude-carbon"
  end

  def caveats
    <<~EOS
      To wire the status line and hooks into Claude Code, run:
        claude-carbon setup
      Before `brew uninstall claude-carbon`, run:
        claude-carbon uninstall
    EOS
  end

  test do
    system bin/"claude-carbon", "setup"
    settings = (testpath/".claude/settings.json").read
    assert_match "#{opt_libexec}/scripts/statusline.sh", settings
    refute_match "Cellar", settings
    assert_path_exists testpath/".claude/claude-carbon/carbon.db"

    session = '{"session_id":"brew","model":{"id":"claude-opus-5"},"cost":{"total_cost_usd":0.5}}'
    assert_match "gCO₂", pipe_output("#{opt_libexec}/scripts/statusline.sh --segment", session)

    system bin/"claude-carbon", "uninstall"
    refute_match "statusline.sh", (testpath/".claude/settings.json").read
  end
end
