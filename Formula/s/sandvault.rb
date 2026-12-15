class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.49.0.tar.gz"
  sha256 "b886c7025032618793a5c69efe89faa77cf832c6860fe8643f257d56208b4736"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9bc277fe49b75886909077b9b8d083b7e3246e40b21ce87dde229993bf0f2018"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5c1af9f90df6493d28fd2d0e2071750c6530639a41f20f6d091fcb38546c9265"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "efc396745441051560a70f133124ea089214c772591f2dc954486bc77cbc510b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5cb1bd6110f487a8b7ea189a29cad4a6adda5a6bae5988d3d434ad630bd82b4f"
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
