class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.47.0.tar.gz"
  sha256 "05d754d290bda07627e01540204e03a87d53ad683258bc39aa10277a439c108b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "609b5bee6731b74c4bc0ab41df2d8b80b5362c80ab415a91f77e3bcf864ef739"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1030e0363a17b8334fa58d3ab8e0470b5ade75779a47d3fd0917afc9fb06b8f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16e71548d57e095e3ade9ecfddcffeab4d777cd520748f89ccb22095adbed885"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8c10e986496253bd92842bb29ac61076546fe3269b004ac0feac17d50a3b067"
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
