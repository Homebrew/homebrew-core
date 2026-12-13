class Easyengine < Formula
  desc "Command-line control panel to manage WordPress sites"
  homepage "https://easyengine.io/"
  url "https://github.com/EasyEngine/easyengine/releases/download/v4.16.0/easyengine.phar"
  sha256 "f00eb92dc40bb374bd7998dd40c9bc7b997bf2b1e438fbd6e94a86633231ceed"
  license "MIT"

  bottle do
    manifest_sha256 "69fb68ec9f6ed6734c65b6e24d6cc5632baa2b419b9bcb7d610dac978155531f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6eea336e971c744a512e80b8e593de1831844055d5ed26592350f5144dc9b9e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6eea336e971c744a512e80b8e593de1831844055d5ed26592350f5144dc9b9e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6eea336e971c744a512e80b8e593de1831844055d5ed26592350f5144dc9b9e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dbce32b262fbb2d74776a1ec77a64b3dc5ee1cec2ab92b700741698b242e1f91"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dbce32b262fbb2d74776a1ec77a64b3dc5ee1cec2ab92b700741698b242e1f91"
  end

  depends_on "dnsmasq"
  depends_on "php"

  # Keg-relocation breaks the formula when it replaces `/usr/local` with a non-default prefix
  on_macos do
    on_intel do
      pour_bottle? only_if: :default_prefix
    end
  end

  deny_network_access!

  def install
    bin.install "easyengine.phar" => "ee"
  end

  test do
    return if OS.linux? # requires `sudo`

    system bin/"ee", "config", "set", "locale", "hi_IN"
    output = shell_output("#{bin}/ee config get locale")
    assert_match "hi_IN", output

    output = shell_output("#{bin}/ee cli info")
    assert_match OS.kernel_name, output
  end
end
