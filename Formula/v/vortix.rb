class Vortix < Formula
  desc "Terminal UI for WireGuard and OpenVPN with live telemetry and leak guarding"
  homepage "https://github.com/Harry-kp/vortix"
  url "https://github.com/Harry-kp/vortix/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "f9a88c50e3e393387f93fad9f3aeacea0df3cf5317dbfdffc9259e5593b882c9"
  license "MIT"
  head "https://github.com/Harry-kp/vortix.git", branch: "main"

  bottle do
    manifest_sha256 "bd12ec7324cd015fe107744f450ba055376270a59421aa9b65d1bca01c5700d1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4973bedf898b9d5f8ddc7354880d5d79819a8dc2273b859d9fd60eb8249183d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73b852b59f7b847f1603f7a6dc9c2567e5e0931148fafeafb8b5bf05423daccb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6fae673c984de1a25ea14893c7f851cd5392b7cf10a20277c722fa5bae19e37"
    sha256 cellar: :any,                 arm64_linux:       "1199d32162bc572aaf44d7579e6e5bf92ac889dc58d57d4c1ee0e26eb9bf4d85"
    sha256 cellar: :any,                 x86_64_linux:      "ae6a195faee3af4602f286696da5f0c8b1680554d20be93ef124c5086e03b1c8"
  end

  depends_on "rust" => :build
  depends_on "openvpn"
  depends_on "wireguard-tools"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/vortix")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vortix --version")
    # Mode names are checked before the root check, so this runs unprivileged.
    assert_match "off, block-on-drop, vpn-only", shell_output("#{bin}/vortix killswitch auto 2>&1", 1)
  end
end
