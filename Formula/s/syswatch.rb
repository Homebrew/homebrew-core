class Syswatch < Formula
  desc "Cross-platform system diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/syswatch"
  url "https://github.com/matthart1983/syswatch/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "88ba754dcb27c40ef1965abebbda448da8cb83306f1a90b6e28cad96d54292e1"
  license "MIT"
  head "https://github.com/matthart1983/syswatch.git", branch: "main"

  bottle do
    manifest_sha256 "9619e7d9ad15c65d66a6f73ac0d2984c8a98b4a4ce3d0eba623699961ed1d460"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bab18c3aab3ffe19a0346d0a81822d8df14c5865dadcc0acea91c7fbc5e88a03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c94a6668f53bba680b3a0c9291d8445fdd83093871657a3aade0f68226273584"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "387db6fce15b1b5f136c6ab1d21d586c9e5b6693657b2df624a25804fd7a60c5"
    sha256 cellar: :any,                 arm64_linux:       "6582e9362aa8439f446821533ec53708406180ad6b8194b2ee115ffb1fb7fd13"
    sha256 cellar: :any,                 x86_64_linux:      "b3f422e72617b16dd47f1de5de8fa6cf3fad9c5e219b9b1acb1ef525e716c26f"
  end

  depends_on "rust" => :build

  on_macos do
    depends_on arch: :arm64 # test fails on Intel macOS
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"

    ENV["TERM"] = "xterm"
    output_log = testpath/"output.log"
    PTY.spawn(bin/"syswatch", [:out, :err] => output_log.to_s) do |r, w, pid|
      r.winsize = [80, 130]
      sleep 2
      # bring up help dialog
      w.write "?"
      sleep 2
    ensure
      Process.kill("TERM", pid)
    end

    output = output_log.read.scrub
    assert_match "Services", output
    # match text in help dialog
    assert_match "Procs tab", output
  end
end
