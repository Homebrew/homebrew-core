class Easyengine < Formula
  desc "Command-line control panel to manage WordPress sites"
  homepage "https://easyengine.io/"
  url "https://github.com/EasyEngine/easyengine/releases/download/v4.16.1/easyengine.phar"
  sha256 "8ecf5676eceea2f084b8535ff583e9b0fd92ec441733ea6609220d83ee34486d"
  license "MIT"

  bottle do
    manifest_sha256 "b8a95ce601801cfd91c5cf1f60460341e2b51c86a7a34d62eb61590b19ec4982"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29ae569dd298d4fba1c7ace986f9f78adf584d5c6740108e9d1d8424b5e5b183"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29ae569dd298d4fba1c7ace986f9f78adf584d5c6740108e9d1d8424b5e5b183"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29ae569dd298d4fba1c7ace986f9f78adf584d5c6740108e9d1d8424b5e5b183"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e6c128cdc820481b6994aa2d5fe30f44cf763e7b95f0f5517d62566f8aba55a6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e6c128cdc820481b6994aa2d5fe30f44cf763e7b95f0f5517d62566f8aba55a6"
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
