class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.48.0.tar.gz"
  sha256 "eacdbabe7db0716c554d4a115441b42415a6fb8060e78bd917782364165e8783"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "acbe4acdd20fa1b876788dca48a03faa4eddb0b048daf93be88d0b9fbf181a4f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbbbf74d56a2a2644469d5d058cc200ad0bbd8903a89ebd3f8f0daf2605a543f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "934d53dc8edf3f9c19cc4df0678de8fc208282355460cc9a9139793d26639579"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e8ba8efdf88a4983c7bd496de6c14eeacce2b36bc3bc34932f4df432e2c256c"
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
    else
      refute_path_exists bin/"sv2"
    end
  end
end
