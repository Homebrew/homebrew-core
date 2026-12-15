class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.26.0.tar.gz"
  sha256 "3d68e3a3ab9303fe4ffd186204736e4d98467629518a307cbe847a8631f6064f"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "004d22ce5abaa3c1aae902c799225595e6a2a0282cae5374f388f8c253bdcfe0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b2171d4a825cd032288219e200ce040955c671670ae54322e719e231915e5f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3b2171d4a825cd032288219e200ce040955c671670ae54322e719e231915e5f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3b2171d4a825cd032288219e200ce040955c671670ae54322e719e231915e5f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d30ae52ea20f34bff141914468c188de99780d6784c3b9be0cba6b96ae54c00f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d30ae52ea20f34bff141914468c188de99780d6784c3b9be0cba6b96ae54c00f"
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
