class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://sandvault.codeofhonor.com"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "4909c969ced47395ff3464d5c1b6ff6bff2a78804b6eb489d556fb3d54b3f3da"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c6bbd950fa5bacbc487ff9b80a66c18a75e4fc4999a0ccf457dbeed3b66fe226"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f8981f5b2ef67250d06977188ade4d6bf0fe85c8510edaeeab51c6bb66e5232"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a7918e03c3484c82f2e7255125e6a812ea13ab74e9fc20ef8720b52671c3502"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b04798197198bff228c1203d790a09742030873f674f51a2071bb0c147db552"
  end

  depends_on :macos

  on_arm do
    depends_on "rust" => :build
  end

  conflicts_with "runit", because: "both install `sv` binaries"

  deny_network_access!

  def fetch
    # sv2 runs only on Apple silicon; Intel Macs get sv alone.
    return unless Hardware::CPU.arm?

    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "sv2/Cargo.toml"
  end

  def install
    if Hardware::CPU.arm?
      system "cargo", "install", *std_cargo_args(path: "sv2/crates/cli")
      system "cargo", "install", *std_cargo_args(root: buildpath/"helper", path: "sv2/crates/helper")
      libexec.install buildpath/"helper/bin/sv2-helper"
      # git runs sv2 under this name to reach repositories in a sandbox
      bin.install_symlink "sv2" => "git-remote-sv2"
      (share/"sandvault2").install "sv2/agents", "sv2/browsers"
      generate_completions_from_executable(bin/"sv2", "host", "completions")
    end

    libexec.install "guest", "helpers", "skills", "sv", "sv-clone", "sv-agentsview-setup", "sv-gh-token"
    bin.write_exec_script libexec/"sv", libexec/"sv-clone", libexec/"sv-agentsview-setup", libexec/"sv-gh-token"
  end

  test do
    assert_match(/^sv version \d+\.\d+\.\d+/, shell_output("#{bin}/sv --version").chomp)
    if Hardware::CPU.arm?
      assert_match("sv2 #{version}", shell_output("#{bin}/sv2 --version"))
      # The built-in agent and browser definitions are found in share/sandvault2.
      help = shell_output("#{bin}/sv2 help all")
      assert_match(/^AGENTS\n.*\bclaude\b/, help)
      assert_match(/^BROWSERS\n.*\bchrome\b/, help)
      assert_match "#compdef sv2", shell_output("#{bin}/sv2 host completions zsh")
      # git-remote-sv2 answers git's first question without starting a session.
      assert_equal "connect\n\n",
        pipe_output("#{bin}/git-remote-sv2 test sv2::default/test", "capabilities\n\n", 0)
    else
      refute_path_exists bin/"sv2"
      refute_path_exists bin/"git-remote-sv2"
    end
  end
end
