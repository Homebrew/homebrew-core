class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.24.0.tar.gz"
  sha256 "cf01255e5b5319fa24dc0dafaf1ca6a81720538fd7b6da60ae3392ea83cb5540"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "a122b199bc82f0bca9d9977c5f4be23448144f4068273c1f89826e688d3aac44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbffbcba2320ce6e25959a75f7e6aa7cdba4a83033b1f0b3fc3e62cd231f9a68"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cbffbcba2320ce6e25959a75f7e6aa7cdba4a83033b1f0b3fc3e62cd231f9a68"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbffbcba2320ce6e25959a75f7e6aa7cdba4a83033b1f0b3fc3e62cd231f9a68"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1787076c2c9c1f4e91c0abc455790f5efdf38359331ff6191b7cb7cf30b92926"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1787076c2c9c1f4e91c0abc455790f5efdf38359331ff6191b7cb7cf30b92926"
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
