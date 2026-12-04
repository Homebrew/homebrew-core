class SnxRs < Formula
  desc "Open-source client for Check Point VPN tunnels"
  homepage "https://github.com/ancwrd1/snx-rs"
  url "https://github.com/ancwrd1/snx-rs/archive/refs/tags/v6.7.1.tar.gz"
  sha256 "214a72e4eda16f620fce4543fa9a7a6d33d6a955d6074a811d5e9fee0ccca09f"
  license "AGPL-3.0-only"
  head "https://github.com/ancwrd1/snx-rs.git", branch: "main"

  bottle do
    manifest_sha256 "29734f3d8c542e8732b437b6c147d7b82aa98bee85414e543847ef35119a62d8"
    sha256 cellar: :any, arm64_golden_gate: "ea762d01878f687c841f31d444c73b21eadbaf77068b97c4084c645e5e7bdd01"
    sha256 cellar: :any, arm64_tahoe:       "9bb859a516b430233cd2d1dffb679ace1cd589df2a27d3bf2d726f582afe3e93"
    sha256 cellar: :any, arm64_sequoia:     "15644cd38dbb279bcdb9735ed975af7586d349dab4519e67bed65f17e292db59"
    sha256 cellar: :any, arm64_linux:       "a6d67b326d28e14f81f74422492b11cb9be0d0abe3bc5b8977293cc330ed05fb"
    sha256 cellar: :any, x86_64_linux:      "ec77f04e5b1019bbc786891f65010b658813a2f56677ed9ee463de8685430745"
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
