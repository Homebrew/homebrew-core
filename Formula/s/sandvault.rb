class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://sandvault.codeofhonor.com"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "38ee8459ee6b5fa3bfe4a9808bcdad55f9166ab7beb94c28824993059219ecf0"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "582742f6982f0eaa69af837852198620b46804e0e04e79e8fd8420a45673442d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c42e0ddb6c6d4cc22de3c105e006ac9f95c7ee2d11c8264a2e8a9b06eeacc2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ae2c3a6dd483baa724852d1e470924a0ea22b73907bb6aea31967c3e962d5f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f376e75816ef8fb8b5e8a4c6b218fe9c59540b06eb3b760f9c029b857174aa8"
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
