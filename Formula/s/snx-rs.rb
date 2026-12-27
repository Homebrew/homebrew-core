class SnxRs < Formula
  desc "Open-source client for Check Point VPN tunnels"
  homepage "https://github.com/ancwrd1/snx-rs"
  url "https://github.com/ancwrd1/snx-rs/archive/refs/tags/v6.9.1.tar.gz"
  sha256 "c17ccc95ce5a186d809ab9224c76e7f811fc84b45ac035865b5e1fbbf7592561"
  license "AGPL-3.0-only"
  head "https://github.com/ancwrd1/snx-rs.git", branch: "main"

  bottle do
    manifest_sha256 "d13b162ede5be043cd59492d3c06c84e0cc290cfda8303d77fed9ad9718dba82"
    sha256 cellar: :any, arm64_golden_gate: "041e347e6655ffb5d3f05ab9db85e1983618bf8b3a6b13f5b3c0aecc62b6807c"
    sha256 cellar: :any, arm64_tahoe:       "2ad13001166689fe0b11a51f6d50375099357df0e0b47b2ed2eec6fc3ecac2fc"
    sha256 cellar: :any, arm64_sequoia:     "ac90e021c5f7eedecc7bc81c661b452ce6ec3b642d6d8c28fca6eb21b53616ad"
    sha256 cellar: :any, arm64_linux:       "b7b91c2aa388a3ce5052714ed8a981a444a3a8ffa1b3277b9df943a4d185a3cd"
    sha256 cellar: :any, x86_64_linux:      "6384b3d8cf4f1e58e594de915c85bd008e55d7555d359fa5fd8117d56a420ac1"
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
