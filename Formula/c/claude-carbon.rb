class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "2b3811e626c11b2558fd03e1879e0b359d156e217457ab3bd46a01b9f6823fbc"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "84c45fa7b058a185a5429f23d88da7d9cfc8a6aee340f6524ba8853c43e28bd0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "997671349271278db692cfa4cb5597a94ad9c210c630e94f6631f899c93efb1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "997671349271278db692cfa4cb5597a94ad9c210c630e94f6631f899c93efb1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "997671349271278db692cfa4cb5597a94ad9c210c630e94f6631f899c93efb1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "36b8f5f4feac651e28422158a0d62cd01627d1c1dd276f957b740ae2fd78e4af"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36b8f5f4feac651e28422158a0d62cd01627d1c1dd276f957b740ae2fd78e4af"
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
