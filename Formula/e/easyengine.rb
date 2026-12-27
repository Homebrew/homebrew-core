class Easyengine < Formula
  desc "Command-line control panel to manage WordPress sites"
  homepage "https://easyengine.io/"
  url "https://github.com/EasyEngine/easyengine/releases/download/v4.16.2/easyengine.phar"
  sha256 "43863dd71ea3bcdff1b47ffea96331cf6316f09bc78353af87a29f912bfb4073"
  license "MIT"

  bottle do
    manifest_sha256 "62510f3ea3e136892bb36aa42bff3756c428650b4b6e341ab4545950740090dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d31d72de55bf026935822b5302705569055150dd14c8d11c17b7c7481854f0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d31d72de55bf026935822b5302705569055150dd14c8d11c17b7c7481854f0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d31d72de55bf026935822b5302705569055150dd14c8d11c17b7c7481854f0e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47d6d084fb13c91d4f1e80d7e035d70ba4f0706d2f6563f17e0c88b1e816a89a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "47d6d084fb13c91d4f1e80d7e035d70ba4f0706d2f6563f17e0c88b1e816a89a"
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
