class AgentBrowser < Formula
  desc "Browser automation CLI for AI agents"
  homepage "https://agent-browser.dev/"
  url "https://github.com/vercel-labs/agent-browser/archive/refs/tags/v0.45.1.tar.gz"
  sha256 "3933d62c5cd4795e50100ece43b8bfd996e97a1f5e00911b2ba2ff7bb6ae872f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0a8b140d2d4031e249e36c02b67ba746c43adb6c897ffbd2d376249a6c8dbc4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c30389b6a3f5d1ace743ea237f613ea370482460b7ec4805c68a22a4b7071349"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "152c0497ca59e08001f504bfd9b745fabc859219a5f5b1f888f34fd702691fac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64be01c1d4b60387ad659e1b98715dc79d8010393b0ab41b912f2b92ecaa4792"
    sha256 cellar: :any,                 arm64_linux:       "5a35e0fef3dbb6d4a284a8d2f111b8796c45b550f2e048d2d3482f0fc838c081"
    sha256 cellar: :any,                 x86_64_linux:      "7b14e321fb64dc9b817e4add5a40dbcd51fe694aa4e93bcce3dceb89021e1d3c"
  end

  depends_on "pnpm@11" => :build
  depends_on "rust" => :build
  depends_on "node"

  allow_network_access! :build

  def install
    # Build the dashboard before Cargo embeds it in the native CLI.
    system "pnpm", "install", "--frozen-lockfile", "--filter", "dashboard", "--ignore-scripts"
    # Homebrew places HOME inside the workspace, so Next needs an explicit root.
    inreplace "packages/dashboard/next.config.ts", '  output: "export",',
              "  output: \"export\",\n  turbopack: { root: #{buildpath.to_s.inspect} },"
    system "pnpm", "run", "build:dashboard"

    # Install the source-built CLI instead of npm's prebuilt platform packages.
    system "cargo", "install", *std_cargo_args(path: "cli", root: libexec)
    libexec.install "skills", "skill-data"
    bin.install_symlink libexec/"bin/agent-browser"
  end

  def caveats
    <<~EOS
      To complete the installation, run:
        agent-browser install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-browser --version")

    sessions = JSON.parse(shell_output("#{bin}/agent-browser --json session list"))
    assert_equal true, sessions["success"]
    assert_empty sessions.dig("data", "sessions")

    skill = JSON.parse(shell_output("#{bin}/agent-browser --json skills get core"))
    assert_equal true, skill["success"]
    assert_equal "core", skill["data"].first["name"]

    shell_output("#{bin}/agent-browser nonexistentcommand 2>&1", 1)
  end
end
