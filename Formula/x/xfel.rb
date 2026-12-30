class Xfel < Formula
  desc "Tiny FEL tool for Allwinner SoCs, supporting ARM and RISC-V chips"
  homepage "https://github.com/xboot/xfel"
  url "https://github.com/xboot/xfel/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "23f60f1690a9702183ddbcd616aaeb12ba94a6f63b9aa4a0737519e2a989c824"
  license "MIT"
  head "https://github.com/xboot/xfel.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "libusb"

  deny_network_access!

  def install
    system "make", "all"
    bin.install "xfel"

    (lib/"udev/rules.d").install Dir["*.rules"] if OS.linux?
  end

  test do
    assert_match "usage:", shell_output(bin/"xfel")
    assert_match "ERROR: No FEL device found!", shell_output("#{bin}/xfel version 2>&1", 255)
  end
end
