class CcSwitchCli < Formula
  desc "All-in-one assistant tool for Claude Code, Codex, Gemini, OpenCode and OpenClaw"
  homepage "https://github.com/SaladDay/cc-switch-cli"
  url "https://github.com/SaladDay/cc-switch-cli/archive/refs/tags/v5.13.1.tar.gz"
  sha256 "4563c62d1d349c2925dca58883f1c97e57ee24a70bcbb00acfb1901b33d0a64c"
  license "MIT"
  head "https://github.com/SaladDay/cc-switch-cli.git", branch: "main"

  bottle do
    manifest_sha256 "1e234483665c87e6b076114cb2c7f69279949f2a43d144bf0719588ae5281830"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eadee478bb7bdbd0cd5699266636bca92eeb9ccee4ae85f8c961f62b3f5ad230"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44df4b69a953ee7bddd1fef65897cfbec5e5560df74df0fd9cba8a0a28954578"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b8910de30b9ca7c5f2a8dbf7390e6102ed67940dfd173cd7166492bc9c47e75"
    sha256 cellar: :any,                 arm64_linux:       "af31c9ec509c9ac38547a2cff18709dd3772944d0fcbb63bb41335cd773f1246"
    sha256 cellar: :any,                 x86_64_linux:      "5d59f6a1e0db4a0a0852bb2b81b449a4a5aec12c282666894a11639f26b83e9e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "src-tauri/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "src-tauri")
    generate_completions_from_executable(bin/"cc-switch", "completions")
  end

  test do
    ENV["HOME"] = testpath.to_s
    ENV["XDG_CONFIG_HOME"] = (testpath/".config").to_s
    ENV["CODEX_HOME"] = (testpath/".codex").to_s
    ENV["CC_SWITCH_CONFIG_DIR"] = (testpath/"cc-switch").to_s
    ENV["ANTHROPIC_API_KEY"] = "cc-switch-test-api-key"
    ENV["CC_SWITCH_BREW_TEST"] = "1"

    output = shell_output("#{bin}/cc-switch env check -a claude")
    assert_match "ANTHROPIC_API_KEY", output
    assert_match "cc-switch-test-api-key", output
    assert_match "conflict", output
  end
end
