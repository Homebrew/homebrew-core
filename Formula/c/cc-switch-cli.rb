class CcSwitchCli < Formula
  desc "All-in-one assistant tool for Claude Code, Codex, Gemini, OpenCode and OpenClaw"
  homepage "https://github.com/SaladDay/cc-switch-cli"
  url "https://github.com/SaladDay/cc-switch-cli/archive/refs/tags/v5.13.0.tar.gz"
  sha256 "1d78e9721582dc3d0b190094309256025ae361d441fd779a1f793dc1e34f6681"
  license "MIT"
  head "https://github.com/SaladDay/cc-switch-cli.git", branch: "main"

  bottle do
    manifest_sha256 "2147dbbbd16880ea0c9cea1ec284e9b1d464d6a6d6c1ceb276892907e2bf6f4e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d50c105e641b4aca3572c5144f537603db5fc15f908c294b8500deb0be80436"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f8520b73f40ef34b7e3a293d1be267216b0beb1fc2b8066fa381e879ab0f0c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "efd0997658195a366fcdc3c8bdff18a55164451cca35f1d266eb929206235490"
    sha256 cellar: :any,                 arm64_linux:       "e3eb70b62327be8366b177bb69332e28997f86b659c210b00ae19286557459c5"
    sha256 cellar: :any,                 x86_64_linux:      "8604509039f40afd8419859260d051c4150615190521577e56870f3dd17b292c"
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
