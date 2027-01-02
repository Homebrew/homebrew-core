class Xfel < Formula
  desc "Tiny FEL tool for Allwinner SoCs, supporting ARM and RISC-V chips"
  homepage "https://github.com/xboot/xfel"
  url "https://github.com/xboot/xfel/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "23f60f1690a9702183ddbcd616aaeb12ba94a6f63b9aa4a0737519e2a989c824"
  license "MIT"
  head "https://github.com/xboot/xfel.git", branch: "main"

  bottle do
    manifest_sha256 "341381d14dd9b473e6703036eb1048faab8468eacf53f527283ebc91774e1b86"
    sha256 cellar: :any, arm64_golden_gate: "1ce314d679c469647507cd151005bd45be00c9ba5e14e8373f5962d3edacfcf3"
    sha256 cellar: :any, arm64_tahoe:       "99b24a516a4993839038fdf932d80699112416a98bd6ea6d59d0472d50a7f1f1"
    sha256 cellar: :any, arm64_sequoia:     "88ed97a27805c78621ef0384517c2d29266f7ba6109333b073e21e540aadeae0"
    sha256 cellar: :any, arm64_linux:       "9fcc597c8a5edf4f52b9bc4608d0ffce93a33c46c0c25b7d147171c28d69c304"
    sha256 cellar: :any, x86_64_linux:      "e5d94ce47516fd965234e6a6df2d46182603b7a0035c1f1df5dfd0b098216e6a"
  end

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
