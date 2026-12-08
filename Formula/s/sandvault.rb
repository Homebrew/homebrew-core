class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.47.0.tar.gz"
  sha256 "05d754d290bda07627e01540204e03a87d53ad683258bc39aa10277a439c108b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "783f905f2975451bb75a4e2ff1f7c9d040dc7035705d53e5e242647b6ddb80aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c123891a02b1b847b0b8218ba66f8841f2ab0100e18f1949da7d705ab89f288b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32a04abc40647d538ce2ba0a898617f6fe66181976d4301977d55aab56f806c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "477dac1d5de614f8b1ed9448d3d098ad2eb7b8b75997781685d03abdfdaec145"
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
