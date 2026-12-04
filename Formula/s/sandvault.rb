class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.45.0.tar.gz"
  sha256 "009e7fe88fbb095697b66cf1070adba98d48cd9d6dd7304f85b9ce9c8f5dc6d9"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "528524a634d25b2542020bdea88d3edac60dc2dc6420f27b2e847e826900afd7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5b3fd604ee259af04cb5495292851fa0083adda56b0511a2119578210b97e25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b13f9b2bfa6e25165e6eb4d848c0b68421d5c2ab8caee6ee30969ea5f0276e2a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f10872e06845a5e5f11dd1af2530f874dab5169b1270d510ef6f927dc3c2ed6"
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
      assert_match(/^Agents: .*\bclaude\b/, help)
      assert_match(/^Browsers: .*\bchrome\b/, help)
    else
      refute_path_exists bin/"sv2"
    end
  end
end
