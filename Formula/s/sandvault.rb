class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://sandvault.codeofhonor.com"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "59f2371a75cf3b90b68e77f053aa42ee6a8a6959cdec18244a4168981a1f135e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "91c871bfded8654a3b82cca04290ea7aeeb55f888ee96420734536c9ad652c98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f142d5a8f789635f1432826efb49e10280a94a57efa4220157db4bcfc4938a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50fe70d46a23d34529f389f1389642cc054013680b1e51b1e29b2a755a56cb06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7874bc088b780082ef40d55d52fc0da9da47bc176f710b6111c9ba74d744115d"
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
    else
      refute_path_exists bin/"sv2"
    end
  end
end
