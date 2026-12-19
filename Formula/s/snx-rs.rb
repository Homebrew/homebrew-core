class SnxRs < Formula
  desc "Open-source client for Check Point VPN tunnels"
  homepage "https://github.com/ancwrd1/snx-rs"
  url "https://github.com/ancwrd1/snx-rs/archive/refs/tags/v6.9.0.tar.gz"
  sha256 "71281b31b626cb07ea92512cf3c8f2b2336abfb8b1b57952f5832aeeb4f1bc98"
  license "AGPL-3.0-only"
  head "https://github.com/ancwrd1/snx-rs.git", branch: "main"

  bottle do
    manifest_sha256 "1cce02196bddec469f090026d6386f4ed10a30fa72b1b0fb5f447ed6b7af0d7a"
    sha256 cellar: :any, arm64_golden_gate: "033d73fbd0b12db27c842bacc5f1ef5e90eb3cdfe31c67b3d4426c12b8465251"
    sha256 cellar: :any, arm64_tahoe:       "156394ef918a59b09776710eab6464d0f96f9394dabf0388a1123d17123ecbfc"
    sha256 cellar: :any, arm64_sequoia:     "c7f71960d312edef83f892d5d06dfbd19bbb45e6b80a531c431281ddcc05b465"
    sha256 cellar: :any, arm64_linux:       "07490f2633307f4684d07ab771ec7d1eb0d0986b888e705f1b0402b2aafbfc0f"
    sha256 cellar: :any, x86_64_linux:      "b9833b0afeef1d9916d1ce8b0f022b5424b8169f196216e1987d453eb5cbbf13"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "fontconfig"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/snx-rs")
    system "cargo", "install", *std_cargo_args(path: "apps/snxctl")

    # The GUI uses Slint. On macOS, enable the `mobile-access` feature
    # for the embedded Mobile Access portal login,
    # since it uses the system WebView (no extra dependencies).
    # On Linux that feature would require GTK4/WebKit6, so it is omitted.
    # This matches upstream's macOS build and its default (non-webkit) Linux build.
    gui_args = std_cargo_args(path: "apps/snx-rs-gui")
    gui_args += ["--features", "snx-rs-gui/mobile-access"] if OS.mac?
    system "cargo", "install", *gui_args

    # snxctl exposes completions via a `completions` subcommand;
    # snx-rs and snx-rs-gui via a `--completions` flag.
    generate_completions_from_executable(bin/"snxctl", "completions")
    generate_completions_from_executable(bin/"snx-rs", shell_parameter_format: "--completions=")
    generate_completions_from_executable(bin/"snx-rs-gui", shell_parameter_format: "--completions=")
  end

  service do
    run [opt_bin/"snx-rs", "-m", "command", "-l", "info"]
    require_root true
    keep_alive crashed: true
    log_path var/"log/snx-rs.log"
    error_log_path var/"log/snx-rs.log"
  end

  test do
    assert_match "VPN client for Check Point security gateway", shell_output("#{bin}/snx-rs --help")

    %w[snx-rs snxctl snx-rs-gui].each do |exe|
      assert_match version.to_s, shell_output("#{bin}/#{exe} --version")
    end

    # Probe localhost (nothing listening) and fail fast without requiring external network.
    assert_match "https://localhost/", shell_output("#{bin}/snx-rs -m info -s localhost 2>&1", 1)
  end
end
