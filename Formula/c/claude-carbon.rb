class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.22.0.tar.gz"
  sha256 "054e4c3efb3dd1b895ca611756750f410210ec1e12738bae80868d325f2892d3"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "78f14082f91d14a660294e714417e3543658500d2c50dec95f27f0176fe10456"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "757e72a21842268212e33a499b9b63dab859ff46a5a6d1c19a3e928e169526c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "757e72a21842268212e33a499b9b63dab859ff46a5a6d1c19a3e928e169526c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "757e72a21842268212e33a499b9b63dab859ff46a5a6d1c19a3e928e169526c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "97e099a09d3d9fae0c9fac062ce5395d4633e55919eefc542d32a0ce79e2fb31"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "97e099a09d3d9fae0c9fac062ce5395d4633e55919eefc542d32a0ce79e2fb31"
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
