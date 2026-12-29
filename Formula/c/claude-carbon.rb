class ClaudeCarbon < Formula
  desc "Estimate the carbon footprint of Claude Code sessions"
  homepage "https://github.com/gwittebolle/claude-carbon"
  url "https://github.com/gwittebolle/claude-carbon/archive/refs/tags/v1.27.0.tar.gz"
  sha256 "febb05f33d57644f12c4f585f8de21a80212c2eb0a7e88176d48669dc99a20ca"
  license "MIT"
  head "https://github.com/gwittebolle/claude-carbon.git", branch: "main"

  bottle do
    manifest_sha256 "713bbc8f19d8ea576ed17da1930a06cc97bed89ea89ea72aad95762d21769977"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0acab12b9b328923a6e106792693cd086e56441c3b5ce3507739b26fa1fca429"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0acab12b9b328923a6e106792693cd086e56441c3b5ce3507739b26fa1fca429"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0acab12b9b328923a6e106792693cd086e56441c3b5ce3507739b26fa1fca429"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "008d457f76b8acd951075c6278439853c75804cac7f330ac9f5ccd1f07096966"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "008d457f76b8acd951075c6278439853c75804cac7f330ac9f5ccd1f07096966"
  end

  uses_from_macos "jq", since: :sequoia
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    # Build an `:all` bottle
    inreplace "scripts/generate-report.sh", "/opt/homebrew", HOMEBREW_PREFIX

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
