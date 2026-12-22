class SatelliteTracker < Formula
  desc "Terminal-based real-time satellite tracking and orbit prediction application"
  homepage "https://github.com/ShenMian/tracker"
  url "https://github.com/ShenMian/tracker/archive/refs/tags/v0.2.3.tar.gz"
  sha256 "d6e6e4769c8dc8836d329fcc58cffe53a9fe6112fd6890d2f9e518e7d88abf5d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d5eb7a40351232e3ddd9e9ac615d3b92a1f904aa721b4681786dd716e050c00c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "62d74610fd418da5a793146fc3b3dcfcb0327dd36f44ddf9412b416c427ea9a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "056399b474fcf363f36480aefab44fa1c81487be2a8a9ed7941e4ff901871aea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "587d5f3b9de256ff41d51d44ab3115ac65587055e75a94adc1699c4b34947673"
    sha256 cellar: :any,                 arm64_linux:       "decc74941094c735fb4b1a694a1b73e536e47cbffc936d75d615dd1f62873b4a"
    sha256 cellar: :any,                 x86_64_linux:      "0812cb24eaaffb5f38421441cc6b59e7cd42febab4b6c19907dd1f22cedf610f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "expect"
    require "pty"

    assert_match version.to_s, shell_output("#{bin}/tracker --version")

    (testpath/".config/tracker/config.toml").write <<~TOML
      [world_map]
      lon_delta_deg = 0
    TOML

    PTY.spawn(bin/"tracker") do |r, w, pid|
      r.winsize = [43, 120]
      r.set_encoding("UTF-8")
      refute_nil r.expect("lon_delta_deg must be a finite number greater than 0, got 0", 10),
        "expected invalid configuration to be rejected"
      refute_nil r.expect("Using default configuration.", 10), "expected fallback to default configuration"
      refute_nil r.expect(/\e\[6n/, 10), "expected cursor position query"
    ensure
      r.close
      w.close
      Process.kill("KILL", pid)
      Process.wait(pid)
    end
  end
end
