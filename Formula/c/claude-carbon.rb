class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.23.0.tar.gz"
  sha256 "de2d01b6ad70e240115ae16787ed3bf460b3959c83d86eecf0c3734de26464e8"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "153743e9ae29ed16429d6857c1d8b7a14587a49dd9443526f8ea5c0df806a86d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b627120197ee76c9f7b1d0a068d1995b2be9dcb73a4e755dae617eb109cd5b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b627120197ee76c9f7b1d0a068d1995b2be9dcb73a4e755dae617eb109cd5b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b627120197ee76c9f7b1d0a068d1995b2be9dcb73a4e755dae617eb109cd5b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c7cb7a38385310145fdc38c5de7f4d66f7ab3bd09edea2f33a9be5fac01f98ab"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c7cb7a38385310145fdc38c5de7f4d66f7ab3bd09edea2f33a9be5fac01f98ab"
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
