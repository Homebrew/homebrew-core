class UsbIds < Formula
  desc "Repository of vendor, device, subsystem and device class IDs used in USB devices"
  homepage "http://www.linux-usb.org/usb-ids.html"
  url "https://deb.debian.org/debian/pool/main/u/usb.ids/usb.ids_2026.12.25.orig.tar.xz"
  sha256 "52a4b46687daae6b6ae8db10d192e40483b88aea0f577a830c9456ef0478f2d0"
  license any_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url "https://deb.debian.org/debian/pool/main/u/usb.ids/"
    regex(/href=.*?usb\.ids[._-]v?(\d+(?:\.\d+)+)\.orig\.t/i)
  end

  bottle do
    manifest_sha256 "e78beae7fad2493cb7447d2640e423a5a9f6dbbc869a219212f7f553d09f92b8"
    sha256 cellar: :any_skip_relocation, all: "f2610a7a037732741f0174b282aa33935553b486233bce884cc5740bf423684c"
  end

  deny_network_access!

  def install
    (share/"misc").install "usb.ids"
  end

  test do
    assert_match "Version: #{version}", File.read(share/"misc/usb.ids", encoding: "ISO-8859-1")
  end
end
