class CcSwitchCli < Formula
  desc "All-in-one assistant tool for Claude Code, Codex, Gemini, OpenCode and OpenClaw"
  homepage "https://github.com/SaladDay/cc-switch-cli"
  url "https://github.com/SaladDay/cc-switch-cli/archive/refs/tags/v5.12.0.tar.gz"
  sha256 "d99c6e28d2442a807833e8dbc14dca831447f200cab2d0b5ed6623b4b1c8e210"
  license "MIT"
  head "https://github.com/SaladDay/cc-switch-cli.git", branch: "main"

  bottle do
    manifest_sha256 "41e1eb944fbfdfb553f15082d84149b5c763bc56819a115a7eb26d2b9c881a7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00780a14939d8e9e8a44d716619af9f5501262eab5846e8bdfc004e1ee05ae9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "caff7448e69df38e275ce127dba465dd6d2226f43e440c94f81446b158188753"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c654fcd2b117d02b01d03894851b5496493049c813f33de13b7b73606d5c54fd"
    sha256 cellar: :any,                 arm64_linux:       "8d782b4a5513ee6e6d2e12f36129be2d714ebbceca8f56e5372d656b0454c90e"
    sha256 cellar: :any,                 x86_64_linux:      "5d30932a5f02c2c43deb6120baa6f532880f40811744445759c8ec9fe6631c5b"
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
