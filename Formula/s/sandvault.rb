class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.51.0.tar.gz"
  sha256 "3a5fe6f66e8560a463c5eb8c449cebb4d9ebae21140b9bb72a9f92481ca6785c"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ae602e87adcdce184ef0ec22b6b4e06ab9815489a100e88f8d52bff956df2cb2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9fba700a5855216edc6265493894060dd9b49bbb41a7677b4b0f8e13dbd5d6d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d28ae59a30d593c23f420c7d68d804e2277a756ef46cfb2c529f6065f2135c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17d82c5944dea1626659f89bf3fb3eaf4202b843d1fae4cbcc6157082fa1b3ba"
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
      help = shell_output("#{bin}/sv2 help all")
      assert_match(/^AGENTS\n.*\bclaude\b/, help)
      assert_match(/^BROWSERS\n.*\bchrome\b/, help)
    else
      refute_path_exists bin/"sv2"
    end
  end
end
