class SnxRs < Formula
  desc "Open-source client for Check Point VPN tunnels"
  homepage "https://github.com/ancwrd1/snx-rs"
  url "https://github.com/ancwrd1/snx-rs/archive/refs/tags/v6.7.2.tar.gz"
  sha256 "b8f9225da6cc2f7d61abcd33189b01f5431ff66b5b787e3357a681899078efd4"
  license "AGPL-3.0-only"
  head "https://github.com/ancwrd1/snx-rs.git", branch: "main"

  bottle do
    manifest_sha256 "9efe9297e0538236740a4e94704bcc3c66e3d5796e07bc2ba8f509a15072e15c"
    sha256 cellar: :any, arm64_golden_gate: "40cc031dff6346f032e3c4bef6c834fea0b1385d3394b1027c36a8916c721523"
    sha256 cellar: :any, arm64_tahoe:       "3c5194f247dfeb11bf3858f2dc789f7b3f2a905eca106b10e37db9a3b26c0a0b"
    sha256 cellar: :any, arm64_sequoia:     "736eae785f14af771b39c966468efa886f5dd64f2a1df79055f48417ad9a633d"
    sha256 cellar: :any, arm64_linux:       "1c8952f46c8fcf7792c3b65d4181c0d475c4f4a09506ab5f6b47f203c8c1c8ab"
    sha256 cellar: :any, x86_64_linux:      "5c7e2045dbc2b150ac565010da4b648628ab3ea07a5ce3a8f0c3171eb2ac4e09"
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
