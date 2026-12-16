class SnxRs < Formula
  desc "Open-source client for Check Point VPN tunnels"
  homepage "https://github.com/ancwrd1/snx-rs"
  url "https://github.com/ancwrd1/snx-rs/archive/refs/tags/v6.8.0.tar.gz"
  sha256 "4d2717bd0cd1582081a70d6a5af7ee20fc49105ea38af312537b5c44c66675cd"
  license "AGPL-3.0-only"
  head "https://github.com/ancwrd1/snx-rs.git", branch: "main"

  bottle do
    manifest_sha256 "06dfc3c56c4373dc83b8d9de1c9c350ebf0dbc290edc7e6c5f4338f293980468"
    sha256 cellar: :any, arm64_golden_gate: "a2059518c3b4692dbf8cf105e5cd49b41b1c69cde591845abf007add1136de72"
    sha256 cellar: :any, arm64_tahoe:       "139f533bf91f1d679f03dc9b0a3ecab5b2f9ef7fe15743e1cf4f5c1f45f43af0"
    sha256 cellar: :any, arm64_sequoia:     "b9e21b9b3ab7cdfcfe9d003edf5ed84fb35ef71e4ef97de179d6076ec2002c7f"
    sha256 cellar: :any, arm64_linux:       "14c01468e1f197b380b6236b3ac7faa7602d7e763c9933a215677d3d2399fa82"
    sha256 cellar: :any, x86_64_linux:      "f7de17771f62d7dd6f088537b2d3356eb7fc20d24faec98eec2c02a7dcb48201"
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
