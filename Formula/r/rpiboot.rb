class Rpiboot < Formula
  desc "Raspberry Pi USB boot tool for Compute Modules"
  homepage "https://github.com/raspberrypi/usbboot"
  url "https://github.com/raspberrypi/usbboot.git",
      tag:      "20261202-080006",
      revision: "053c56d3178aedc0be4e1521c72b42e9fd4cdfce"
  version "20261202-080006"
  license "Apache-2.0"
  head "https://github.com/raspberrypi/usbboot.git", branch: "master"

  livecheck do
    url :stable
    regex(/^(\d{8}-\d{6})$/i)
  end

  bottle do
    manifest_sha256 "a8fb729a39595ec5b003519df6f8597bc650a7384d3e24e436e12e6866e41d02"
    sha256 arm64_golden_gate: "3a21198e53d74e8df2817a368ed5108c34e7da7affdc5534bb0c4f9f695eab2b"
    sha256 arm64_tahoe:       "b2d1bc799da34dd5244b9d9b806dc9e53ce9d15ad50c1d6218b016d9a387092c"
    sha256 arm64_sequoia:     "3130dd6a91d96a767cfbb4a3a509008c1898a38924a36a9a1cc16632aaa7b1ed"
    sha256 arm64_linux:       "3b7a854ef4aecf4c252fdbabb45bae7958886f4d4a0a788e0955927738b19b30"
    sha256 x86_64_linux:      "00f7044e0762ef726c0ee779c95fe9bb695e213f75334c72cad38975e9089e3e"
  end

  depends_on "pkgconf" => :build
  depends_on "libusb"

  uses_from_macos "vim" => :build # for xxd

  deny_network_access!

  def install
    bin.mkpath
    system "make", "install", "INSTALL_PREFIX=#{prefix}"
  end

  def caveats
    <<~EOS
      To boot a Compute Module with the default mass storage gadget:
        sudo rpiboot -d "$(brew --prefix rpiboot)"/share/rpiboot/mass-storage-gadget64
    EOS
  end

  test do
    assert_match "RPIBOOT: build-date", shell_output("#{bin}/rpiboot --version")
    assert_match "Usage: rpiboot", shell_output("#{bin}/rpiboot --help")
  end
end
