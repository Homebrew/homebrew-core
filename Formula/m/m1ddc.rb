class M1ddc < Formula
  desc "Control external displays (USB-C/DisplayPort Alt Mode) using DDC/CI on M1 Macs"
  homepage "https://github.com/waydabber/m1ddc"
  url "https://github.com/waydabber/m1ddc/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "180f9d922fb41e5cf8334ab7902232110c4a31006094425393bbfbb7647d038b"
  license "MIT"
  head "https://github.com/waydabber/m1ddc.git", branch: "main"

  bottle do
    manifest_sha256 "8278f82db70431652d1e7e0a6c141782e825cd61394630c2f4b1d097788721e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c3942c00014d573408a5118ad7a54997ed16f034b8abd8a3105aa4193d881b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c63f1d81b017555698fe488a7d7899eaadc8db51b4a135a4bee4ab95a75ac459"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4eb8628e29bab322d6cbc2c73a9f1de90f0cd2b0fe099ad1585fcf2eb8966809"
  end

  depends_on arch: :arm64
  depends_on macos: :monterey

  deny_network_access!

  def install
    system "make"
    bin.install "m1ddc"
  end

  test do
    # Ensure helptext is rendered
    assert_includes shell_output("#{bin}/m1ddc help", 1), "Control an external display over DDC/CI"

    # Attempt getting maximum luminance (usually 100),
    # will return code 1 if a screen can't be found (e.g., in CI)
    assert_match(/(\d*)|(Could not find a suitable external display\.)/, pipe_output("#{bin}/m1ddc get luminance"))
  end
end
