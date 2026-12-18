class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://sandvault.codeofhonor.com"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.50.0.tar.gz"
  sha256 "07cdbe88663567b791b59d2d55c923f31e2422f9844d8bda41d3564ecbb80e65"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "95c526e899ff924f56c7c8408dddce1cda744bac72097a39538148993ed43930"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d389988fd0c89ec97768e9cb31352531d6e9aa08fe6a96a312283db537ccef8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44e98d1451a341b8347fa7f6b97982562c3331ae94fc787d47607ba55c1d4a24"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "014a164b56b4c22f883e8665e756aabfce1eea62e325f0fff78ec21083ede06a"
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
    # sv2, a pre-release of sandvault 2, runs only on Apple silicon.
    # `sv2 install` copies sv2-helper from libexec to a root-owned path;
    # sv2 finds its agents and browsers in share/sandvault2.
    if Hardware::CPU.arm?
      system "cargo", "install", *std_cargo_args(path: "sv2/crates/cli")
      system "cargo", "install", *std_cargo_args(root: buildpath/"helper", path: "sv2/crates/helper")
      libexec.install buildpath/"helper/bin/sv2-helper"
      (share/"sandvault2").install "sv2/agents", "sv2/browsers"
      generate_completions_from_executable(bin/"sv2", "host", "completions")
    end

    libexec.install "guest", "helpers", "skills", "sv", "sv-clone", "sv-agentsview-setup", "sv-gh-token"
    bin.write_exec_script libexec/"sv", libexec/"sv-clone", libexec/"sv-agentsview-setup", libexec/"sv-gh-token"
  end

  test do
    assert_equal "sv version #{version}", shell_output("#{bin}/sv --version").chomp
    if Hardware::CPU.arm?
      assert_match(/^sv2 \d+\.\d+\.\d+$/, shell_output("#{bin}/sv2 --version"))
      # The built-in agent and browser definitions are found in share/sandvault2.
      help = shell_output("#{bin}/sv2 --help")
      assert_match(/^AGENTS\n.*\bclaude\b/, help)
      assert_match(/--browser=BROWSER .*\bchrome\b/, help)
      assert_match "#compdef sv2", shell_output("#{bin}/sv2 host completions zsh")
    else
      refute_path_exists bin/"sv2"
    end
  end
end
