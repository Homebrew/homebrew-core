class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.44.0.tar.gz"
  sha256 "ed0cd44b37785bc13a859961d42077bc37290f356d8eae23f121d81a935403ea"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5bf63c53a597ac71c77c36f5e58a627acdedc4a5d745f52ef4fa2551b37557f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84d7f8b97eef45fc972081abf07e9070d04742e519a4c5db747df59efc2e2b9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d1cee1f4c80309ec5e4b0622a463946ff8ebd0c0d2d2f64373a804a47856a6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c423a7abc1404c73ccc1eee8c277ef81e551351fc012ec2d908c9d448361a3d"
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

  def caveats
    s = <<~EOS
      Before `brew uninstall sandvault`, remove the sandbox accounts and
      files that sv created outside the Homebrew prefix:
        sv uninstall --all
    EOS
    on_arm do
      s += <<~EOS

        sv2 is a pre-release of sandvault 2, installed alongside sv on Macs
        with Apple silicon. Intel Macs get sv only.
        Before using it, and again whenever it says so after an upgrade, run:
          sv2 install
        Before `brew uninstall sandvault`, also run `sv2 uninstall` to remove
        what `sv2 install` put outside the Homebrew prefix.
      EOS
    end
    s
  end

  test do
    assert_equal "sv version #{version}", shell_output("#{bin}/sv --version").chomp
    if Hardware::CPU.arm?
      assert_match(/^sv2 \d+\.\d+\.\d+$/, shell_output("#{bin}/sv2 --version"))
      # The built-in agent and browser definitions are found in share/sandvault2.
      help = shell_output("#{bin}/sv2 --help")
      assert_match(/^Agents: .*\bclaude\b/, help)
      assert_match(/^Browsers: .*\bchrome\b/, help)
    else
      refute_path_exists bin/"sv2"
    end
  end
end
