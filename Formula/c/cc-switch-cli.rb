class CcSwitchCli < Formula
  desc "All-in-one assistant tool for Claude Code, Codex, Gemini, OpenCode and OpenClaw"
  homepage "https://github.com/SaladDay/cc-switch-cli"
  url "https://github.com/SaladDay/cc-switch-cli/archive/refs/tags/v5.13.0.tar.gz"
  sha256 "1d78e9721582dc3d0b190094309256025ae361d441fd779a1f793dc1e34f6681"
  license "MIT"
  head "https://github.com/SaladDay/cc-switch-cli.git", branch: "main"

  bottle do
    manifest_sha256 "744b7665b629cd0ce2e326a8e844f920b7dce5bd41bb3383a5311eff3c567b1b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3d4c468f46f6cf42e6c7a00939e82f4e571d176d3d4fed1da14a60f341c0580"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "255a1976c8fa02bca637afd889d99a8678c7971928b5f0a87799099d8f68cee6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0a95d413151605c3e1bed6bed2a251a2569e948c3c37780763bcb31bd5c679f"
    sha256 cellar: :any,                 arm64_linux:       "2b0e64e565ca35731c99eb216c85614ca003f5318d54bcc99c76ea84c70aa9b6"
    sha256 cellar: :any,                 x86_64_linux:      "0acbff183a71463cefb1894ccb2a0f800ae5b7e06869bac760e7db0eaeeb433f"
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
