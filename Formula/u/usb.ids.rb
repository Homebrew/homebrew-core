class UsbIds < Formula
  desc "Repository of vendor, device, subsystem and device class IDs used in USB devices"
  homepage "http://www.linux-usb.org/usb-ids.html"
  url "https://deb.debian.org/debian/pool/main/u/usb.ids/usb.ids_2026.11.25.orig.tar.xz"
  sha256 "0d23319eec09c457a80786dd2f0728113238fbd08682a9e722dd48ce13a02bcd"
  license any_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url "https://deb.debian.org/debian/pool/main/u/usb.ids/"
    regex(/href=.*?usb\.ids[._-]v?(\d+(?:\.\d+)+)\.orig\.t/i)
  end

  bottle do
    manifest_sha256 "6a4333ff49cadafb8effbdd8b25fb022f4f3c94d7c26df46b7acefda370b62a4"
    sha256 cellar: :any_skip_relocation, all: "ff5a989ae95954f0e88395677498ab436be9913051f627ef709a8b6594bcf0a5"
  end

  deny_network_access!

  def install
    (share/"misc").install "usb.ids"
  end

  test do
    assert_match "Version: #{version}", File.read(share/"misc/usb.ids", encoding: "ISO-8859-1")
  end
end
