class Sandvault < Formula
  desc "Run AI agents isolated in a sandboxed macOS user account"
  homepage "https://github.com/webcoyote/sandvault"
  url "https://github.com/webcoyote/sandvault/archive/refs/tags/v1.44.0.tar.gz"
  sha256 "ed0cd44b37785bc13a859961d42077bc37290f356d8eae23f121d81a935403ea"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "dee9714fd7ea763436ebedc96536e25cd2b3506d86379fde1a66c5d77178fabb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c04e35471e8daa1973e7f6351314bbbc3f3ad7b719da3fdbe677a858e423693"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9924be67e228e7bb6292b9c6cdc1a760cde589c19b13e4b3b1979bf7a1ac228b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac06d6664118cea929ed67226c1174ca02e4d20bfef37a429370490bdb4ccde1"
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
