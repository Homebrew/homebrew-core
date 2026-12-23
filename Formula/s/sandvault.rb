class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://sandvault.codeofhonor.com"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.55.0.tar.gz"
  sha256 "028bb91b4751dd3ca5e92aa1acf437a45df48669c58b7bf9ed6efd605c989c39"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "365bba73e0be8d2bbd13cbc18e8a9d6b592e78e772a87a4c0b6f404c03f3e2d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8423b6951b30453863506498802151fa4af36fece864f9f122d4af5380958eb6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98ea8fdcfde6ead711c18e7c0c8c8375820bf0a383146746077ce49ce6785740"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "911dba27c5df5a27272f570d54e6b73a2f2fdce83b34ae05229e2667905566f8"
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
      help = shell_output("#{bin}/sv2 help all")
      assert_match(/^AGENTS\n.*\bclaude\b/, help)
      assert_match(/^BROWSERS\n.*\bchrome\b/, help)
      assert_match "#compdef sv2", shell_output("#{bin}/sv2 host completions zsh")
    else
      refute_path_exists bin/"sv2"
    end
  end
end
